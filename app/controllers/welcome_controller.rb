class WelcomeController < ApplicationController
  def index
    @mysql_version = begin
      ActiveRecord::Base.connection.select_value("SELECT VERSION()")
    rescue StandardError
      "unavailable"
    end
  end

  # Partial page update consumed by the <turbo-frame id="time"> on the
  # welcome page: Turbo swaps only this frame's content, no full reload.
  def time
    render partial: "time"
  end
end
