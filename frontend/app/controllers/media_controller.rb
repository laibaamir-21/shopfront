class MediaController < ApplicationController
  def product_image
    filename = File.basename(params[:filename].to_s)
    proxy_image("/images/products/#{filename}")
  end

  def upload_image
    filename = File.basename(params[:filename].to_s)
    proxy_image("/uploads/#{filename}")
  end

  private

  def proxy_image(path)
    resp = api.raw_get(path)
    if resp.code.to_i == 200
      expires_in 1.day, public: true
      send_data resp.body,
                type: resp["content-type"] || "image/jpeg",
                disposition: "inline"
    else
      head :not_found
    end
  rescue StandardError => e
    Rails.logger.error("Media proxy error for #{path}: #{e.message}")
    head :bad_gateway
  end
end
