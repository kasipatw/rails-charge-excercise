class CsvFilesController < ApplicationController
  def index
    @csv_files = CsvFile.order(created_at: :desc)
  end

  def show
    @csv_file = CsvFile.find(params[:id])
    @charges = @csv_file.charges.order(:id)
  end

  def new
    @csv_file = CsvFile.new
  end

  def create
    file = params.require(:csv_file).permit(:raw_file)[:raw_file]
    @csv_file = CsvFile.new(
      file_name: file&.original_filename.to_s,
      status: :pending
    )
    @csv_file.raw_file.attach(file) if file

    # if @csv_file.save
    #   ParseCsvJob.perform_later(@csv_file.id)
    #   redirect_to @csv_file, notice: "Upload received. Parsing in background."
    # else
    #   render :new, status: :unprocessable_entity
    # end
  end
end
