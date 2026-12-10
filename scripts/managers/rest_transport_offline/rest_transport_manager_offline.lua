-- chunkname: @scripts/managers/rest_transport_offline/rest_transport_manager_offline.lua

RestTransportManagerOffline = class(RestTransportManagerOffline)

local json = require("PlayFab.json")
local SIMULATE_RESPONSE_DELAY = 0.4

RestTransportManagerOffline.init = function (self, endpoints)
	self._endpoints = endpoints
	self._requests = {}
end

RestTransportManagerOffline.destroy = function (self)
	local requests = self._requests

	if requests then
		local time, dt = Managers.time:time_and_delta("main")

		while #requests > 0 do
			self:update(false, dt, time)

			time = time + SIMULATE_RESPONSE_DELAY
		end

		self._requests = nil
	end
end

RestTransportManagerOffline.update = function (self, handle_callbacks, dt, t)
	local requests = self._requests

	if #requests == 0 then
		return
	end

	local request = requests[1]
	local response_time = request.response_time

	if not response_time then
		response_time = t + SIMULATE_RESPONSE_DELAY
		request.response_time = response_time
	end

	if t < response_time then
		return
	end

	table.remove(requests, 1)

	local verb = request.verb
	local url = request.url
	local body = request.body
	local endpoints = self._endpoints[verb]
	local matching_endpoint

	for key, func in pairs(endpoints) do
		if string.find(url, key) then
			matching_endpoint = func

			break
		end
	end

	if matching_endpoint then
		local params = body and json.decode(body)

		matching_endpoint(params, callback(self, "_request_cb", request, handle_callbacks))
	elseif handle_callbacks and request.cb then
		local error_message = string.format("[RestTransportManagerOffline] Couldn't find any endpoint matching %q", tostring(url))

		request.cb(false, 404, {}, error_message, request.userdata)
	end
end

RestTransportManagerOffline._request_cb = function (self, request, handle_callbacks, result)
	if handle_callbacks and request.cb then
		local response = json.encode({
			code = 200,
			data = result,
		})

		request.cb(true, 200, {}, response, request.userdata)
	end
end

RestTransportManagerOffline.post = function (self, url, body, headers, request_cb, userdata)
	local requests = self._requests

	requests[#requests + 1] = {
		verb = "POST",
		url = url,
		body = body,
		cb = request_cb,
		userdata = userdata,
	}
end

RestTransportManagerOffline.get = function (self, url, headers, request_cb, userdata)
	assert(false, "[RestTransportManagerOffline] GET not implemented")
end

RestTransportManagerOffline.put = function (self, url, body, headers, request_cb, userdata)
	assert(false, "[RestTransportManagerOffline] PUT not implemented")
end

RestTransportManagerOffline.delete = function (self, url, body, headers, request_cb, userdata)
	assert(false, "[RestTransportManagerOffline] DELETE not implemented")
end

RestTransportManagerOffline.patch = function (self, url, body, headers, request_cb, userdata)
	assert(false, "[RestTransportManagerOffline] PATCH not implemented")
end
