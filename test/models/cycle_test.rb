require "test_helper"

# == Schema Information
#
# Table name: cycles
#
#  id          :uuid             not null, primary key
#  active      :boolean
#  description :text
#  identifier  :string
#  title       :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#
class CycleTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
end
