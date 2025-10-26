require "cloudinary"

class Api::V1::UsersController < ApplicationController
  skip_before_action :verify_authenticity_token
  # before_action :set_user, only: %i[ show edit create update destroy ]

  # GET /users or /users.json
  def index
    @users = User.all

    render json: @users
  end

  # GET /users/except/1
  def except
    @users = User.all_except(params[:id])

    render json: {
      message: "Users fetched successfully",
      data: @users
    }, status: :ok
  end

  # GET /users/1 or /users/1.json
  def show
    @user = User.find(params[:id])
    render json: @user
  end

  # GET /users/new
  def new
    @user = User.new
  end

  # POST /users/join
  def join
    user = User.find_by_username(params[:username])
    status_code = :ok

    if !user
      user = register(params[:username])
      status_code = :created
      ActionCable.server.broadcast "RoomsChannel",
      {
        type: "newUser",
        user: user
      }
    end

    render json: {
      user: user,
      message: "User joined successfully"
    }, status: status_code
  end

  # POST /users/upload_profile_pic
  def upload_profile_pic
    @user = User.find(params[:user_id])

    unless params[:file].present?
      return render json: {
        message: "No file provided"
      }, status: :unprocessable_entity
    end

    begin
      # Upload to Cloudinary
      result = Cloudinary::Uploader.upload(params[:file])
      cloudinary_url = result["secure_url"]

      # Update user's profile picture
      if @user.update(profile_pic: cloudinary_url)

        ActionCable.server.broadcast "RoomsChannel",
        {
          type: "updateProfilePic",
          user: @user
        }

        render json: {
          message: "Profile picture uploaded successfully",
          user: @user
        }, status: :ok
      else
        render json: {
          message: "Failed to update profile picture",
          errors: @user.errors.full_messages
        }, status: :unprocessable_entity
      end
    rescue => e
      render json: {
        message: "Failed to upload image to Cloudinary",
        error: e.message
      }, status: :internal_server_error
    end
  end

  # POST /users/update_username
  def update_username
    @user = User.find(params[:user_id])
    if @user.update(username: params[:username])
      render json: {
        message: "Username updated successfully",
        user: @user
      }, status: :ok
    end

    ActionCable.server.broadcast "RoomsChannel",
    {
      type: "updateUsername",
      user: @user
    }
  end

  # GET /users/1/edit
  def edit
  end

  # POST /users or /users.json
  def create
    @user = User.new(user_params)

    if @user.save
      render json: {
        message: "User created successfully",
        user: @user
      }, status: :created
    else
      render json: {
        message: "Failed to create user",
        errors: @user.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /users/1 or /users/1.json
  def update
    @user = User.find(params[:id])
    if @user.update(user_params)
      render json: {
        message: "User updated successfully",
        user: @user
      }, status: :ok
    else
      render json: {
        message: "Failed to update user",
        errors: @user.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # DELETE /users/1 or /users/1.json
  def destroy
    @user = User.find(params[:id])
    @user.destroy!

    render json: {
      message: "User deleted successfully"
    }, status: :ok
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_user
      @user = User.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def user_params
      params.require(:user).permit(:username, :profile_pic)
    end

    def register(username)
      user = User.create(username: username)
      user
    end
end
