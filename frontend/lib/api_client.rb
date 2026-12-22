require "net/http"
require "json"
require "uri"

# HTTP JSON client used by the Frontend tier to communicate with the Backend API tier.
class ApiClient
  class ApiError < StandardError
    attr_reader :status, :body

    def initialize(message, status: 500, body: {})
      super(message)
      @status = status
      @body = body
    end
  end

  def self.base_url
    ENV.fetch("BACKEND_API_URL", "http://localhost:3001").chomp("/")
  end

  def initialize(token: nil, cart_id: nil)
    @token = token
    @cart_id = cart_id
  end

  def get(path, params: {})
    request(:get, path, params: params)
  end

  def post(path, body: {})
    request(:post, path, body: body)
  end

  def patch(path, body: {})
    request(:patch, path, body: body)
  end

  def delete(path)
    request(:delete, path)
  end

  def raw_get(path)
    uri = URI("#{self.class.base_url}#{path}")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == "https"
    http.open_timeout = 5
    http.read_timeout = 10
    http.request(Net::HTTP::Get.new(uri.request_uri))
  end

  private

  def request(method, path, params: {}, body: nil)
    uri = URI("#{self.class.base_url}#{path}")
    if params.present?
      clean = params.compact_blank
      uri.query = URI.encode_www_form(clean) if clean.any?
    end

    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = uri.scheme == "https"
    http.open_timeout = 5
    http.read_timeout = 15

    req = case method
          when :get    then Net::HTTP::Get.new(uri.request_uri)
          when :post   then Net::HTTP::Post.new(uri.request_uri)
          when :patch  then Net::HTTP::Patch.new(uri.request_uri)
          when :delete then Net::HTTP::Delete.new(uri.request_uri)
          end

    req["Accept"] = "application/json"
    req["Authorization"] = "Bearer #{@token}" if @token.present?
    req["X-Cart-Id"] = @cart_id.to_s if @cart_id.present?

    if body && %i[post patch].include?(method)
      req["Content-Type"] = "application/json"
      req.body = body.to_json
    end

    response = http.request(req)
    parsed = parse_json(response.body)
    { status: response.code.to_i, ok: response.code.to_i.between?(200, 299), data: parsed }
  rescue Errno::ECONNREFUSED, SocketError, Net::OpenTimeout, Net::ReadTimeout => e
    Rails.logger.error("Backend API connection error (#{method.upcase} #{uri}): #{e.message}")
    { status: 503, ok: false, data: { "error" => "Backend service is currently unavailable. Please try again." } }
  end

  def parse_json(raw)
    return {} if raw.blank?

    JSON.parse(raw)
  rescue JSON::ParserError
    { "error" => "Invalid response from backend service." }
  end
end
