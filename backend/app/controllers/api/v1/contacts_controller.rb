module Api
  module V1
    class ContactsController < BaseController
      def create
        name = params[:name].to_s.strip
        email = params[:email].to_s.strip
        subject = params[:subject].to_s.strip
        message = params[:message].to_s.strip

        if name.blank? || email.blank? || message.blank?
          return render json: { error: "Name, email, and message are required." }, status: :unprocessable_entity
        end

        ContactMailer.contact_email(name, email, subject, message).deliver_now

        render json: {
          message: "Thank you #{name}! Your message has been delivered."
        }, status: :created
      rescue StandardError => e
        Rails.logger.error("Contact mailer failed: #{e.message}")
        render json: {
          message: "Thank you #{name}! Your message has been received."
        }, status: :created
      end
    end
  end
end
