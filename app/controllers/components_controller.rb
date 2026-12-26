# Gallery of UI components in the style of the scaffold, at /components.
# Every example is a partial in app/views/components/examples. The page renders
# it as a preview and shows its source, so the two can never drift apart.
# Owned by osu-rails-base: changes made here are overwritten by bin/update.
class ComponentsController < ApplicationController
  EXAMPLES = {
    page: %w[page_header breadcrumb navbar tabs accordion],
    actions: %w[buttons dropdown dialog],
    data: %w[table detail card stats progress history attachments avatar badges empty_state pagination],
    forms: %w[form form_grid filter nested_form],
    messages: %w[alerts dismissible_alert]
  }.freeze

  # The examples use routes and Devise helpers that this application does not
  # have to have. The methods below stand in for them until it does.
  helper_method :projects_path, :new_project_path, :project_path, :edit_project_path,
                :issues_path, :issue_path, :new_user_session_path, :destroy_user_session_path,
                :user_signed_in?, :current_user, :rails_blob_path

  # Records that exist only on this page, so the examples do not depend on any
  # model of the application.
  module SampleRecord
    extend ActiveSupport::Concern

    included do
      include ActiveModel::Model
      include ActiveModel::Attributes

      attribute :id, :integer

      # Defined on the class itself, after ActiveModel::Model, which brings its
      # own versions of model_name and persisted?.

      # "Project" instead of "ComponentsController::SampleProject", so forms and
      # routes look like those of a real model.
      def self.model_name
        ActiveModel::Name.new(self, nil, name.demodulize.delete_prefix("Sample"))
      end

      def persisted? = id.present?

      # SimpleForm picks the input from the attribute type, as with Active Record.
      def has_attribute?(name) = self.class.attribute_types.key?(name.to_s)
      def type_for_attribute(name) = self.class.attribute_types[name.to_s]
    end
  end

  class SampleProject
    include SampleRecord

    attribute :name, :string
    attribute :description, :string
    attribute :owner, :string
    attribute :status, :string
    attribute :due_date, :date
    attribute :public, :boolean, default: false

    validates :name, presence: true

    def to_s = name
  end

  class SampleIssue
    include SampleRecord

    attribute :subject, :string
    attribute :description, :string
    attribute :status, :string
    attribute :priority, :string
    attribute :start_date, :date
    attribute :due_date, :date
    attribute :estimated_hours, :integer
    attribute :done_ratio, :integer

    attr_accessor :time_entries, :attachments

    # Makes simple_fields_for treat time entries as nested attributes.
    def time_entries_attributes=(attributes)
    end
  end

  class SampleTimeEntry
    include SampleRecord

    attribute :spent_on, :date
    attribute :hours, :float
    attribute :comments, :string

    def _destroy = false
  end

  SampleUser = Data.define(:first_name, :last_name) do
    def to_s = "#{first_name} #{last_name}"
  end
  SampleJournal = Data.define(:user, :notes, :created_at)
  SampleAttachment = Data.define(:filename, :byte_size)

  def index
    @examples = EXAMPLES

    @projects = [
      SampleProject.new(id: 1, name: "Website redesign", owner: "Jana Nováková", status: "in_progress",
                        due_date: Date.current + 14, description: "New look of the company website."),
      SampleProject.new(id: 2, name: "Mobile app", owner: "Petr Svoboda", status: "new", due_date: Date.current + 45),
      SampleProject.new(id: 3, name: "Data migration", owner: "Eva Dvořáková", status: "done", due_date: Date.current - 3)
    ]
    @project = @projects.first
    @invalid_project = SampleProject.new(status: "new").tap(&:validate)

    @issue = SampleIssue.new(id: 7, subject: "Contact form does not send e-mails", status: "in_progress",
                             priority: "high", start_date: Date.current - 2, due_date: Date.current + 5,
                             estimated_hours: 6, done_ratio: 60)
    @issue.time_entries = [
      SampleTimeEntry.new(id: 1, spent_on: Date.current - 1, hours: 2.5, comments: "Debugging"),
      SampleTimeEntry.new(id: 2, spent_on: Date.current, hours: 1, comments: "Fix and tests")
    ]
    @issue.attachments = [
      SampleAttachment.new(filename: "error-log.txt", byte_size: 18_432),
      SampleAttachment.new(filename: "screenshot.png", byte_size: 254_976)
    ]

    @user = SampleUser.new(first_name: "Jana", last_name: "Nováková")
    @journals = [
      SampleJournal.new(user: @user, notes: "Moved to in progress, the SMTP settings look wrong.", created_at: 2.days.ago),
      SampleJournal.new(user: SampleUser.new(first_name: "Petr", last_name: "Svoboda"),
                        notes: "Fixed on staging, please check.", created_at: 3.hours.ago)
    ]

    @open_issues_count = 12
    @overdue_issues_count = 3
    @spent_hours = 34.5

    @issues = Kaminari.paginate_array(Array.new(42)).page(params[:page]).per(5)
  end

  private
    def projects_path(...) = defined?(super) ? super : "#"
    def new_project_path(...) = defined?(super) ? super : "#"
    def project_path(...) = defined?(super) ? super : "#"
    def edit_project_path(...) = defined?(super) ? super : "#"
    def issues_path(...) = defined?(super) ? super : "#"
    def issue_path(...) = defined?(super) ? super : "#"
    def new_user_session_path(...) = defined?(super) ? super : "#"
    def destroy_user_session_path(...) = defined?(super) ? super : "#"
    def user_signed_in? = defined?(super) ? super : true
    def current_user = defined?(super) ? super : @user

    # The attachments here are not stored by Active Storage, so the real helper
    # would fail on them.
    def rails_blob_path(*) = "#"
end
