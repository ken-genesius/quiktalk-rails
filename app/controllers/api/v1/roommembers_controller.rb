class Api::V1::RoommembersController < ApplicationController
  before_action :set_roommember, only: %i[ show edit update destroy ]

  # GET /roommembers or /roommembers.json
  def index
    @roommembers = Roommember.all
  end

  # GET /roommembers/1 or /roommembers/1.json
  def show
  end

  # GET /roommembers/new
  def new
    @roommember = Roommember.new
  end

  # GET /roommembers/1/edit
  def edit
  end

  # POST /roommembers or /roommembers.json
  def create
    @roommember = Roommember.new(roommember_params)

    respond_to do |format|
      if @roommember.save
        format.html { redirect_to @roommember, notice: "Roommember was successfully created." }
        format.json { render :show, status: :created, location: @roommember }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @roommember.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /roommembers/1 or /roommembers/1.json
  def update
    respond_to do |format|
      if @roommember.update(roommember_params)
        format.html { redirect_to @roommember, notice: "Roommember was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @roommember }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @roommember.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /roommembers/1 or /roommembers/1.json
  def destroy
    @roommember.destroy!

    respond_to do |format|
      format.html { redirect_to roommembers_path, notice: "Roommember was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_roommember
      @roommember = Roommember.find(params[:id])
    end

    # Only allow a list of trusted parameters through.
    def roommember_params
      params.require(:roommember).permit(:user_id, :room_id)
    end
end
