class HealthController < ApplicationController
  def show
    backend = api.get("/api/v1/health")
    ok = backend[:ok]
    render json: {
      status: ok ? "ok" : "degraded",
      service: "shopfront-frontend",
      backend_url: ApiClient.base_url,
      backend: backend[:data]
    }, status: ok ? :ok : :service_unavailable
  end
end
