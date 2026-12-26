# Dates and times use the browser's own picker (<input type="date">) instead
# of the three selects SimpleForm renders by default. Owned by osu-rails-base.
class DateTimeInput < SimpleForm::Inputs::DateTimeInput
  private
    def use_html5_inputs?
      true
    end
end
