class ChargesController < ApplicationController
  def show
    @csv_file = CsvFile.find(params[:csv_file_id])
    @charge = @csv_file.charges.find(params[:id])
    @transactions = @charge.transactions.order(:id)
  end
end
