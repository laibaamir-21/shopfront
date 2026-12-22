class UploadsController < ActionController::API
  UPLOAD_DIR = Rails.root.join("storage", "uploads").freeze

  def show
    filename = File.basename(params[:filename].to_s)
    path = UPLOAD_DIR.join(filename)

    if filename.blank? || !File.file?(path)
      return head :not_found
    end

    content_type = Marcel::MimeType.for(Pathname.new(path)) if defined?(Marcel)
    content_type ||= case File.extname(filename).downcase
                     when ".jpg", ".jpeg" then "image/jpeg"
                     when ".png"          then "image/png"
                     when ".webp"         then "image/webp"
                     when ".gif"          then "image/gif"
                     else "application/octet-stream"
                     end

    send_file path, type: content_type, disposition: "inline"
  end
end
