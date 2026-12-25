class LogosController < ApplicationController
  allow_unauthenticated_access

  def show
    type, bytes = Site.logo_file
    return head(:not_found) if bytes.nil?

    response.headers["content-security-policy"] = "default-src 'none'; style-src 'unsafe-inline'; sandbox"
    expires_in(1.year, public: true)
    send_data(bytes, type: type, disposition: :inline)
  end
end
