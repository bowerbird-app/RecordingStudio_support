# frozen_string_literal: true

require "test_helper"

class SupportSectionsDomainTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(
      email: "sections-#{SecureRandom.hex(4)}@example.com",
      password: "Password",
      password_confirmation: "Password"
    )
    Current.actor = @user
    @admin_root, @center = admin_support_tree(@user)
    @root_recording = @center
  end

  teardown do
    Current.actor = nil
  end

  test "page cannot nest under workspace and section cannot nest" do
    section = record_support_section(@root_recording, title: "Getting started")

    refute RecordingStudio.parent_allowed?(
      child_type: "RecordingStudioSupport::SupportPage",
      parent_recording: @root_recording
    )
    refute RecordingStudio.parent_allowed?(
      child_type: "RecordingStudioSupport::SupportSection",
      parent_recording: section
    )

    assert_raises(RecordingStudio::InvalidParent) do
      @admin_root.record(RecordingStudioSupport::SupportPage) do |page|
        page.title = "Orphan page"
      end
    end

    assert_raises(RecordingStudio::InvalidParent) do
      @admin_root.record(
        RecordingStudioSupport::SupportSection,
        parent_recording: section
      ) do |nested|
        nested.title = "Nested"
      end
    end
  end

  test "moveable moves a page between sections" do
    getting_started = record_support_section(@root_recording, title: "Getting started")
    billing = record_support_section(@root_recording, title: "Billing")
    page = record_support_page(
      @root_recording,
      getting_started,
      title: "How do I sign in?",
      body: "Use the email you were given."
    )

    moved = RecordingStudioSupport::Pages.move!(
      recording: page,
      parent_recording: billing,
      actor: @user
    )

    assert_equal billing.id, moved.parent_recording_id
    assert_equal @admin_root.id, moved.root_recording_id
    assert_equal 1, moved.events.where(action: "moved").count

    assert_raises(RecordingStudio::InvalidParent) do
      RecordingStudioSupport::Pages.move!(
        recording: page,
        parent_recording: @root_recording,
        actor: @user
      )
    end
  end

  test "orderable on a section sorts its pages" do
    section = record_support_section(@root_recording, title: "Getting started")
    first = record_support_page(@root_recording, section, title: "First page")
    second = record_support_page(@root_recording, section, title: "Second page")

    section.recording_studio_orderable_reorder!(
      ordered_recording_ids: [second.id, first.id],
      actor: @user
    )

    assert_equal [second.id, first.id], section.recording_studio_orderable_children.map(&:id)
  end

  test "trashing a section cascade-trashes its pages and empty sections trash cleanly" do
    occupied = record_support_section(@root_recording, title: "Getting started")
    empty = record_support_section(@root_recording, title: "Billing")
    page = record_support_page(@root_recording, occupied, title: "How do I sign in?")

    occupied.recording_studio_trashable_trash!(actor: @user)
    page.reload
    assert occupied.trashed_at
    assert page.trashed_at, "Trashable subtree trash hides pages under a trashed section"

    empty.recording_studio_trashable_trash!(actor: @user)
    assert empty.trashed_at
    assert empty.trash_root
  end

  test "public section show hides drafts" do
    section = record_support_section(@root_recording, title: "Getting started")
    live = record_support_page(@root_recording, section, title: "Live in section")
    draft = record_support_page(@root_recording, section, title: "Draft in section")
    publish!(live, slug: "live-in-section-#{SecureRandom.hex(4)}", status: "published")
    publish!(draft, slug: "draft-in-section-#{SecureRandom.hex(4)}", status: "draft")

    titles = RecordingStudioSupport::Pages.public_for_section(section).map(&:title)
    assert_includes titles, "Live in section"
    refute_includes titles, "Draft in section"

    kept_counts = RecordingStudioSupport::Pages.kept_count_by_section([section])
    public_counts = RecordingStudioSupport::Pages.public_count_by_section([section])
    assert_equal 2, kept_counts.fetch(section.id)
    assert_equal 1, public_counts.fetch(section.id)
  end

  test "section slug comes from the title and updates on revise" do
    title = "Getting started #{SecureRandom.hex(4)}"
    section = record_support_section(@root_recording, title: title)
    assert_equal title.parameterize, section.recordable.slug

    same_title = RecordingStudioSupport::Sections.revise!(
      recording: section,
      title: title,
      actor: @user
    )
    assert_equal title.parameterize, same_title.recordable.slug

    revised_title = "Onboarding tips #{SecureRandom.hex(4)}"
    revised = RecordingStudioSupport::Sections.revise!(
      recording: same_title,
      title: revised_title,
      actor: @user
    )
    assert_equal revised_title.parameterize, revised.recordable.slug
    assert_equal revised.id, RecordingStudioSupport::Sections.find_kept_by_slug!(slug: revised_title.parameterize).id
    assert_raises(ActiveRecord::RecordNotFound) do
      RecordingStudioSupport::Sections.find_kept_by_slug!(slug: title.parameterize)
    end
  end

  test "section icon stores a heroicons name and clears when blank" do
    section = RecordingStudioSupport::Sections.create!(
      root_recording: @root_recording,
      title: "Billing #{SecureRandom.hex(4)}",
      icon: "Credit_Card",
      actor: @user
    )
    assert_equal "credit-card", section.recordable.icon

    revised = RecordingStudioSupport::Sections.revise!(
      recording: section,
      title: section.recordable.title,
      icon: "  ",
      actor: @user
    )
    assert_nil revised.recordable.icon

    invalid = RecordingStudioSupport::SupportSection.new(title: "Nope", icon: "not a name!")
    refute invalid.valid?
    assert_includes invalid.errors[:icon].join, "Heroicons"
  end

  test "reserved and unsafe slugs keep standard error types" do
    reserved = RecordingStudioSupport::SupportSection.new(title: "Routes", slug: "new")

    refute_predicate reserved, :valid?
    assert_includes reserved.errors[:slug], "is reserved"
    assert(reserved.errors.details[:slug].any? { |entry| entry[:error] == :exclusion })

    unsafe = RecordingStudioSupport::SupportSection.new(title: "Routes", slug: "Not Safe")

    refute_predicate unsafe, :valid?
    assert_includes unsafe.errors[:slug], "must use URL-safe lowercase slug segments"
    assert(unsafe.errors.details[:slug].any? { |entry| entry[:error] == :invalid })

    I18n.with_locale(:fr) do
      french = RecordingStudioSupport::SupportSection.new(title: "Routes", slug: "new")

      refute_predicate french, :valid?
      assert_includes french.errors[:slug], "est réservé"
    end
  end

  test "duplicate section titles get distinct slugs" do
    title = "Billing #{SecureRandom.hex(4)}"
    first = record_support_section(@root_recording, title: title)
    second = record_support_section(@root_recording, title: title)

    assert_equal title.parameterize, first.recordable.slug
    assert_equal "#{title.parameterize}-2", second.recordable.slug
  end

  test "for_root search matches former ILIKE for blank partial mixed-case and no-match" do
    billing = record_support_section(@root_recording, title: "Zephyr inbox #{SecureRandom.hex(6)}")
    getting_started = record_support_section(@root_recording, title: "Nimbus onboard #{SecureRandom.hex(6)}")
    developers = record_support_section(@root_recording, title: "Quasar hooks #{SecureRandom.hex(6)}")

    titles = lambda do |query|
      RecordingStudioSupport::Sections.for_root(@root_recording, query: query)
                                      .map { |recording| recording.recordable.title }
                                      .sort
    end

    created_titles = [billing, getting_started, developers].map { |recording| recording.recordable.title }
    assert_empty created_titles - titles.call(nil)
    assert_equal [billing.recordable.title], titles.call(billing.recordable.title)
    assert_equal [getting_started.recordable.title], titles.call(getting_started.recordable.title)
    assert_empty titles.call("no-such-help-section")

    scoped_elsewhere = RecordingStudioSupport::Sections.for_root(
      RecordingStudio.create_root_recording!(
        Workspace.create!(name: "Other #{SecureRandom.hex(4)}"),
        actor: @user
      ),
      query: billing.recordable.title
    )
    assert_empty scoped_elsewhere

    assert_equal billing.id,
                 RecordingStudioSupport::Sections.for_root(@root_recording, query: billing.recordable.title).sole.id
    assert_equal getting_started.id,
                 RecordingStudioSupport::Sections.for_root(@root_recording, query: getting_started.recordable.title).sole.id
    assert_includes RecordingStudioSupport::Sections.public_index(query: developers.recordable.slug).map(&:id),
                    developers.id
  end

  test "SupportSection.search uses pg_trgm against title and slug" do
    record_support_section(@root_recording, title: "Refund policy")
    record_support_section(@root_recording, title: "Shipping labels")

    hits = RecordingStudioSupport::SupportSection.search("refund", unscoped: true).map(&:title)

    assert_equal ["Refund policy"], hits
    assert_equal :pg_trgm, RecordingStudioSearch::Registry.entry_for(RecordingStudioSupport::SupportSection).backend
    assert_equal %i[title slug], RecordingStudioSearch::Registry.entry_for(RecordingStudioSupport::SupportSection).against
  end

  private

  def publish!(page_recording, slug:, status:)
    result = RecordingStudioPublishable::Services::Publishables::Update.call(
      parent_recording: page_recording,
      actor: @user,
      attributes: { slug: slug, status: status }
    )
    raise result.error if result.failure?
  end

end
