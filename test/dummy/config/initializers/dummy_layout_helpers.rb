# frozen_string_literal: true

# Core default layout is used by Users, Admin, and public help.
ActiveSupport.on_load(:action_view) do
  include DummyLayoutHelper
end
