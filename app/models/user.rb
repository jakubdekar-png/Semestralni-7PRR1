# == Schema Information
#
# Table name: users
#
#  id                     :integer          not null, primary key
#  email                  :string           default(""), not null
#  encrypted_password     :string           default(""), not null
#  remember_created_at    :datetime
#  reset_password_sent_at :datetime
#  reset_password_token   :string
#  role                   :integer          default("student"), not null
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#
# Indexes
#
#  index_users_on_email                 (email) UNIQUE
#  index_users_on_reset_password_token  (reset_password_token) UNIQUE
#  index_users_on_role                  (role)
#
class User < ApplicationRecord
  devise :database_authenticatable, :recoverable, :rememberable, :validatable

  enum :role, { student: 0, teacher: 1, admin: 2 }

  has_one :teacher, dependent: :destroy
  has_one :student, dependent: :destroy

  validates :role, presence: true

  def display_name
    if teacher.present?
      teacher.full_name_with_titles
    elsif student.present?
      student.full_name
    else
      email
    end
  end

  def role_label
    I18n.t("enums.user.role.#{role}")
  end
end
