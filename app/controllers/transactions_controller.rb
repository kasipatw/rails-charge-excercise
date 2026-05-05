class TransactionsController < ApplicationController
  def show
    @csv_file = CsvFile.find(params[:csv_file_id])
    @charge = @csv_file.charges.find(params[:charge_id])
    @transaction = @charge.transactions.find(params[:id])
  end
end
