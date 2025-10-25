require "cloudinary"

Cloudinary.config do |config|
  config.cloud_name = env("CLOUDINARY_CLOUD_NAME")
  config.api_key = env("CLOUDINARY_API_KEY")
  config.api_secret = env("CLOUDINARY_API_SECRET")
end
