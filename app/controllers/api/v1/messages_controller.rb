require "cloudinary"

class Api::V1::MessagesController < ApplicationController
  skip_before_action :verify_authenticity_token
  before_action :set_message, only: %i[ show edit update destroy ]

  # GET /messages or /messages.json
  def index
    @messages = Message.all
    render json: @messages
  end

  # GET /messages/1 or /messages/1.json
  def show
  end

  # GET /messages/new
  def new
    @message = Message.new
  end

  # GET /messages/1/edit
  def edit
  end

  # POST /messages or /messages.json
  def create
    room_id = params[:room_id]
    user_id = params[:user_id]
    image = params[:image].present? ? params[:image] : nil

    user = User.find(user_id)
    room = Room.find(room_id)

    cloudinary_url = nil
    if image
      begin
        # Upload to Cloudinary
        result = Cloudinary::Uploader.upload(image)
        cloudinary_url = result["secure_url"]
      rescue => e
        return render json: {
          message: "Failed to upload image to Cloudinary",
          error: e.message
        }, status: :internal_server_error
      end
    end

    message = user.messages.create(body: params[:body], room_id: room_id, image: cloudinary_url)

    message_with_user = message.attributes.merge(user: user)

    ActionCable.server.broadcast "MessagesChannel_#{room_id}",
    {
      type: "newMessages",
      message: message_with_user,
      room: room
    }

    render json: {
      message: "Message send successfully",
      data: {
        message: message_with_user,
        room: room
      }
    }, status: :created
  end

  # PATCH/PUT /messages/1 or /messages/1.json
  def update
    respond_to do |format|
      if @message.update(message_params)
        format.html { redirect_to @message, notice: "Message was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @message }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @message.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /messages/1 or /messages/1.json
  def destroy
    @message.destroy!

    respond_to do |format|
      format.html { redirect_to messages_path, notice: "Message was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_message
      @message = Message.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def message_params
      params.require(:message).permit(:body, :image)
    end
end
