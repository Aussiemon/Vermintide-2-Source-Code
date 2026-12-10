-- chunkname: @scripts/managers/backend/playfab_https_curl.lua

local json = require("PlayFab.json")
local PlayFabSettings = require("PlayFab.PlayFabSettings")

PlayFabHttpsCurlData = PlayFabHttpsCurlData or {}
PlayFabHttpsCurlData.request_id = PlayFabHttpsCurlData.request_id or 0
PlayFabHttpsCurlData.active_requests = PlayFabHttpsCurlData.active_requests or {}

local MAX_RETRIES = 2
local retry_codes = {
	1199,
	1342,
	1133,
	1287,
	1127,
	1131,
	1214,
	1123,
	1101,
}

local function on_error(request_data, result, id, error_override)
	local error_code

	if result.data and result.data.Error then
		local logs = result.data.Logs

		if logs then
			for i = 1, #logs do
				local log = logs[i]
				local data = log.Data

				if data then
					local api_error = data.apiError

					if api_error then
						error_code = api_error.errorCode
					end
				end
			end
		end
	elseif result.errorCode then
		error_code = result.errorCode
	end

	local retry = table.contains(retry_codes, error_code)

	if not retry then
		local data = result.data
		local logs = data and data.Logs

		if logs then
			for i = 1, #logs do
				local log = logs[i]

				if log.Message == "RetriableError" or log.Data and log.Data.error == "Timeout" then
					retry = true

					break
				end
			end
		end
	end

	if retry and request_data.retries < MAX_RETRIES then
		local url = request_data.url
		local body = request_data.body
		local headers = request_data.headers
		local request_cb = request_data.request_cb
		local options = request_data.options
		local request = json.decode(body)

		if not request.FunctionParameter then
			request.FunctionParameter = {}
		end

		request.FunctionParameter.retry = true
		request.FunctionParameter.final_retry = request_data.retries + 1 == MAX_RETRIES
		body = json.encode(request)
		headers[4] = "content-length: " .. tostring(string.len(body))

		Managers.curl:post(url, body, headers, request_cb, id, options)

		request_data.retries = request_data.retries + 1

		local override = error_override and string.format(" | Error Override: %s", error_override) or ""

		printf("[PLAYFAB HTTPS CURL] RESENDING REQUEST. Id: %s | Error Code: %s%s", id, error_code, override)
		Crashify.print_exception("Backend_Error", "RESENDING REQUEST: %s", request_data)
	else
		error_code = error_override and error_override or error_code

		Managers.backend:playfab_api_error(result, error_code)

		PlayFabHttpsCurlData.active_requests[id] = nil
	end
end

function curl_callback(success, code, headers, data, id)
	local request_data = PlayFabHttpsCurlData.active_requests[id]

	if success then
		local _, response = pcall(json.decode, data)

		if response and type(response) == "table" then
			if response.code == 200 and response.data and not response.data.Error then
				request_data.onSuccess(response.data)

				PlayFabHttpsCurlData.active_requests[id] = nil
			elseif request_data.onFail then
				request_data.onFail(response)

				PlayFabHttpsCurlData.active_requests[id] = nil
			else
				on_error(request_data, response, id)
			end
		else
			local error_data = {
				error = "ServiceUnavailable",
				errorCode = 1123,
				status = "",
				code = code,
			}

			if data then
				error_data.errorMessage = "Could not deserialize response from server: " .. tostring(data)
			else
				error_data.errorMessage = "Could not deserialize response from server: NO DATA"
			end

			on_error(request_data, error_data, id)
		end
	else
		local error_data = {
			error = "ServiceUnavailable",
			errorCode = 1123,
			status = "",
			code = code,
		}

		if data then
			error_data.errorMessage = "Could not deserialize response from server: " .. tostring(data)
		else
			error_data.errorMessage = "Could not deserialize response from server: NO DATA"
		end

		on_error(request_data, error_data, id, tostring(data))
	end
end

local PlayFabHttpsCurl = {}

PlayFabHttpsCurl.MakePlayFabApiCall = function (url_path, request, auth_key, auth_value, on_success_callback, optional_on_fail_callback)
	local json_request = json.encode(request)
	local headers = {
		"X-ReportErrorAsSuccess: true",
		"X-PlayFabSDK: " .. PlayFabSettings._internalSettings.sdkVersionString,
		"Content-Type: application/json",
		"content-length: " .. string.len(json_request),
	}

	if auth_key then
		headers[#headers + 1] = auth_key .. ": " .. auth_value
	end

	local base_url = "https://" .. PlayFabSettings.settings.titleId .. ".playfabapi.com"
	local id = PlayFabHttpsCurlData.request_id + 1
	local curl_manager = Managers.curl
	local full_url = base_url .. url_path
	local options = {
		[curl_manager._curl.OPT_SSL_OPTIONS] = curl_manager._curl.SSLOPT_NO_REVOKE,
	}
	local request_data = {
		retries = 0,
		onSuccess = on_success_callback,
		onFail = optional_on_fail_callback,
		url = full_url,
		body = json_request,
		headers = headers,
		request_cb = curl_callback,
		id = id,
		options = options,
	}

	PlayFabHttpsCurlData.active_requests[id] = request_data

	if GameSettingsDevelopment.use_offline_backend then
		local rest_manager = Managers.rest_transport

		rest_manager:post(full_url, json_request, headers, curl_callback, id, "playfab")
	else
		curl_manager:post(full_url, json_request, headers, curl_callback, id, options)
	end

	PlayFabHttpsCurlData.request_id = id
end

return PlayFabHttpsCurl
