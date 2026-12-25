module Downloads
  extend ActiveSupport::Concern

  private

  def download(filename, type:)
    file = Tempfile.new("download")
    request.env[Rack::RACK_TEMPFILES] = [*request.env[Rack::RACK_TEMPFILES], file]
    yield file
    file.flush
    send_file(file.path, filename: filename, type: type)
  end
end
