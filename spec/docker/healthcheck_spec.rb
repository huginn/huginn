require "open3"
require "socket"
require "tmpdir"

describe "the multi-process Docker health check" do
  def with_http_status(code)
    TCPServer.open("127.0.0.1", 0) do |server|
      listener = Thread.new do
        socket = server.accept
        request = socket.gets("\r\n\r\n")
        socket.write("HTTP/1.1 #{code} Test\r\n" \
                     "Location: http://127.0.0.1:1/\r\n" \
                     "Content-Length: 0\r\nConnection: close\r\n\r\n")
        request
      ensure
        socket&.close
      end

      yield server.local_address.ip_port
      expect(listener.join(3)).not_to be_nil
      expect(listener.value).to start_with("GET /about HTTP/1.1\r\n")
    ensure
      listener&.kill
      listener&.join
    end
  end

  { 200 => 0, 301 => 0, 503 => 22 }.each do |http_code, exit_status|
    it "exits #{exit_status} on HTTP #{http_code} at the configured port" do
      with_http_status(http_code) do |port|
        Dir.mktmpdir("huginn-health-check") do |directory|
          settings = File.join(directory, "env")
          File.write(settings, "IP=0.0.0.0\nPORT=#{port}\n")
          script = File.expand_path("../../docker/multi-process/scripts/healthcheck", __dir__)
          output, status = Open3.capture2e({ "http_proxy" => "http://127.0.0.1:1", "no_proxy" => "" }, "bash", script, settings)
          expect(status.exitstatus).to eq(exit_status), output
        end
      end
    end
  end
end
