module Faraday
  class Request
    # Place inside redirect middleware so every destination is checked before dispatch.
    class HttpOnly < Middleware
      def call(env)
        unless env.url.is_a?(URI::HTTP) && env.url.host.present?
          raise Faraday::Error, "Only HTTP and HTTPS destinations are supported"
        end

        @app.call(env)
      end
    end
  end
end
