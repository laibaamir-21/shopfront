class PagesController < ApplicationController
  def home
  end

  def about
  end

  def contact
  end

  def create_contact
    res = api.post("/api/v1/contact", body: {
      name: params[:name],
      email: params[:email],
      subject: params[:subject],
      message: params[:message]
    })

    if res[:ok]
      redirect_to contact_path, notice: res[:data]["message"] || "Thank you! Your message has been delivered."
    else
      redirect_to contact_path, alert: res[:data]["error"] || "Could not send message. Please try again."
    end
  end
end
