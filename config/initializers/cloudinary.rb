require "cloudinary"

Cloudinary.config do |config|
  # Get the cloud name from the environment variable CLOUDINARY_CLOUD_NAME
  config.cloud_name = ENV["CLOUDINARY_CLOUD_NAME"]
  config.api_key = ENV["CLOUDINARY_API_KEY"]
  config.api_secret = ENV["CLOUDINARY_API_SECRET"]
end
