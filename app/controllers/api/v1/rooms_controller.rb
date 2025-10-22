class Api::V1::RoomsController < ApplicationController
  skip_before_action :verify_authenticity_token
  before_action :set_room, only: %i[ show edit update destroy ]

  # GET /rooms or /rooms.json
  def index
    @rooms = Room.all

    render json: @rooms
  end

  # GET /rooms/1 or /rooms/1.json
  def show
    render json: @room
  end

  # GET /rooms/new
  def new
    @room = Room.new
  end

  # GET /rooms/1/edit
  def edit
  end

  # POST /rooms or /rooms.json
  def create
    @room = Room.new(room_params)

    if @room.save
      render json:{
        message: "Room created successfully",
        room: @room
      }, status: :created
    else
      render json: {
        message: "Failed to create room",
        errors: @room.errors.full_messages
      }, status: :unprocessable_entity
    end

  end

  # PATCH/PUT /rooms/1 or /rooms/1.json
  def update
    if @room.update(room_params)
      render json: {
        message: "Room updated successfully",
        room: @room
      }, status: :ok
    else
      render json: {
        message: "Failed to update room",
        errors: @room.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # DELETE /rooms/1 or /rooms/1.json
  def destroy
    @room.destroy!

    render json: {
      message: "Room deleted successfully"
    }, status: :ok
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_room
      @room = Room.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def room_params
      params.require(:room).permit(:name, :is_private)
    end
end
