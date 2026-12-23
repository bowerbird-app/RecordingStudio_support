# Recording Studio Support

The support team writes help pages. People help themselves at `/help`. Signed-in users and the support team talk in a Support inbox. Tickets and help sections sit under a `SupportCenter`. Hosts usually record that center during setup. A later create makes another. Each ticket’s thread is a MessageGroup tagged to that ticket, not a parent.

Help pages sit in a section under SupportCenter. Each page has a title and a formatted body. Pictures go in that body. A page can go to trash. The support team picks a section by moving the page. The support team lands in **Admin Support** (`/admin`). Write, preview, Publish, and uploads live under `/admin/support`. Access is Admin plus Accessible on the SupportCenter or its admin-root parent — not a workspace `:edit` grant. Logged-out visitors read at `/help` (slug URLs) and live pages under a section. Drafts stay hidden. Signed-in people open `/help/messages`; the support team opens `/admin/support/messages`. Both screens render the Messages gem chat partial — do not fork Chat::Layout or Chat::Panel. JSON for sections and pages is optional: add Recording Studio API in the **host** (dummy does). Gates stay Accessible. Endpoints: [docs/api.md](docs/api.md).

## Install

Add the gem next to Recording Studio, Accessible, Admin, Attachable, Publishable, Messages, Search, and Flatpack. The tags in the first block are the dummy-tested pins in `test/dummy/Gemfile.lock` (Recording Studio 7.15.0, Accessible 0.69.1, Admin 2.19.0). Support 0.47.0 requires Recording Studio `>= 7.15.0` for the default-layout SEO slots and Publishable `>= 1.15.0` for `seo_head_tags` and `publishable_head_tags(layout_slots: true)`. The constraint block below is the gemspec floor. GitHub hosting is not a reason to skip the gemspec pins. ViewComponent stays on `>= 4.14, < 5` (this repo locks `4.19.0`).

```ruby
# Gemfile
gem "recording_studio", ">= 7.15.0", "< 8.0", github: "bowerbird-app/RecordingStudio", tag: "v7.15.0"
gem "recording_studio_accessible", ">= 0.69.1", "< 2.0", github: "bowerbird-app/RecordingStudio_accessible", tag: "v0.69.1"
gem "recording_studio_admin", ">= 2.19.0", "< 3.0", github: "bowerbird-app/RecordingStudio_admin", tag: "v2.19.0"
gem "recording_studio_attachable", ">= 0.28.0", "< 2.0", github: "bowerbird-app/RecordingStudio_attachable", tag: "v0.31.0"
gem "recording_studio_trashable", ">= 0.17.0", "< 2.0", github: "bowerbird-app/RecordingStudio_trashable", tag: "v1.0.1"
gem "recording_studio_orderable", ">= 0.10.0", "< 2.0", github: "bowerbird-app/RecordingStudio_orderable", tag: "v0.10.0"
gem "recording_studio_publishable", ">= 1.15.0", "< 2.0", github: "bowerbird-app/RecordingStudio_publishable", tag: "v1.15.1"
gem "recording_studio_icons", github: "bowerbird-app/RecordingStudio_icons", tag: "v0.4.0"
gem "recording_studio_moveable", ">= 5.0.0", "< 7.0", github: "bowerbird-app/RecordingStudio_moveable", tag: "v6.0.0"
gem "recording_studio_messages", ">= 0.60.0", "< 2.0", github: "bowerbird-app/RecordingStudio_messages", tag: "v0.60.0"
gem "recording_studio_metrics", ">= 0.9.0", "< 2.0", github: "bowerbird-app/RecordingStudio_metrics", tag: "v0.9.0"
gem "recording_studio_logs", ">= 0.8.0", "< 1.0", github: "bowerbird-app/RecordingStudio_logs", tag: "v0.8.0"
gem "recording_studio_views", ">= 0.14.0", "< 2.0", github: "bowerbird-app/RecordingStudio_views", tag: "v0.14.0"
gem "recording_studio_notifications", ">= 0.32.0", "< 2.0", github: "bowerbird-app/RecordingStudio_notifications", tag: "v0.32.2"
gem "recording_studio_notifications_email", ">= 0.5.4", "< 2.0",
    github: "bowerbird-app/RecordingStudio_notifications_email", tag: "v0.5.4"
gem "recording_studio_search", ">= 0.14.0", "< 2.0",
    github: "bowerbird-app/RecordingStudio_search", tag: "v0.14.0"
gem "recording_studio_support", github: "bowerbird-app/RecordingStudio_support"
# Host-owned auth (not a Support gemspec dependency):
gem "recording_studio_user", github: "bowerbird-app/RecordingStudio_users", tag: "v0.33.0"
gem "flat_pack", ">= 0.2.0", "< 1.0", github: "bowerbird-app/flatpack", tag: "v0.5.12"
gem "view_component", "4.19.0"
```

```ruby
# gemspec / host Gemfile constraints
gem "recording_studio", ">= 7.15.0", "< 8.0"
gem "flat_pack", ">= 0.2.0", "< 1.0"
gem "view_component", ">= 4.14", "< 5"
gem "recording_studio_accessible", ">= 0.44.0", "< 2.0"
gem "recording_studio_admin", ">= 2.16.0", "< 3.0"
gem "recording_studio_attachable", ">= 0.28.0", "< 2.0"
gem "recording_studio_trashable", ">= 0.17.0", "< 2.0"
gem "recording_studio_orderable", ">= 0.10.0", "< 2.0"
gem "recording_studio_publishable", ">= 1.15.0", "< 2.0"
gem "recording_studio_search", ">= 0.14.0", "< 2.0"
gem "recording_studio_moveable", ">= 5.0.0", "< 7.0"
gem "recording_studio_messages", ">= 0.60.0", "< 2.0"
gem "recording_studio_metrics", ">= 0.9.0", "< 2.0"
gem "recording_studio_views", ">= 0.14.0", "< 2.0"
gem "recording_studio_notifications", ">= 0.32.0", "< 2.0"
gem "recording_studio_notifications_email", ">= 0.5.4", "< 2.0"
```

Pin the GitHub release tags above. Those releases accept Recording Studio 7, so this repo does not rewrite sibling gemspecs at Bundler load. Messages `v0.60.0` keeps the conversation header hooks Support uses for support-team Status, mount `recipients:` / `after_send:`, `send_message(recipients:)`, and `notification_type:` on `register_message_center`. Support registers `:support_message_received` (`audience: :admin`, `category: :messages`) so email stays a default channel for the support team. Messages keeps its own `:message_received` (`category: :messages`, `default_channels: [:in_app]`, `audience: :user`). `:push` is in `available_channels` only, so it stays off until someone turns it on in Notification preferences. The title, body, and trigger live on that registration. Messages sends `conversation` and `body` and does not pass title or body keys. Hosts need Messages `>= 0.60.0`, Notifications `>= 0.32.0`, Accessible `>= 0.69.1` (Messages 0.60 requires that floor), and an ActiveJob backend. Notices run in `NotifyGrantedActorsJob` after commit. A customer who cannot `:view` the conversation root receives Messages `:message_received_personal` ("Your messages"). People on the support team who can view that root receive `:support_message_received` when the host registers the `:support` message center with `notification_type: RecordingStudioSupport::SUPPORT_MESSAGE_RECEIVED_TYPE`. Without that center option, those notices fall back to Messages `:message_received` (in-app only). `audience: :admin` badges the Support messages row and hides it from notification settings unless the recipient has Accessible `:view` on `AdminRoot`. Existing `:message_received` preferences are not copied to `:support_message_received`. The support mount stays `access: :inherited`. Inbox and ticket visibility still use that inherited grant. Notices use the mount `recipients:` hook, which returns direct members of the group. The sender is left out. Before any support-team reply, only the customer is seated, so a customer message notifies nobody. Each support-team person who replies is seated with `:edit` and is then notified on later customer messages. An ApiClient never joins. There is no un-join and no ticket assignee. The ticket creator still gets `:edit` on that one group. Attachable `v0.31.0`, Publishable `v1.15.1`, Notifications `v0.32.2`, and Users `v0.33.0` depend on API `>= 1.1.0`, `< 2.0`. The dummy Gemfile pins API `v1.31.0`. API stays off the Support gemspec. Support 0.42.0 boots on an older API: public ticket create passes `parent: :server` only when `register_resource_handler` accepts that keyword. Only if you upgrade `recording_studio_api` to 1.22, that release needs Recording Studio `>= 7.7.0`, Accessible `>= 0.50.0`, Admin `>= 2.19.0` when Admin is loaded, and `config/recording_studio_api.yml`. API 1.22 loads that file at boot and Rails raises when it is missing. Recording Studio 7 refuses writes unless the host sets `config.authorize_write`. `root_recording_for` only finds a root. Create one with `create_root_recording!(recordable, actor:)`. Dummy's callback allows the write because seeds and tests record help before Accessible grants exist. A production host checks the actor and the root. Copy Recording Studio's events migration so `recording_studio_events.root_recording_id` exists before writing events. Kept page, section, center, and ticket reads use `Recording.kept` and `RecordingStudio.kept_sql`. Trashable `v1.0.1` registers `:trashable` and no longer ships `kept_sql`. Admin `v2.18.0` resolves the admin root with `access_recording_resolver`. Root Switchable `v0.16.0` requires Accessible `:view` on the mounted switch page when a current root is selected.

Then:

```bash
bundle install
bin/rails generate recording_studio_search:install
bin/rails generate recording_studio_messages:install
bin/rails generate recording_studio_notifications:install
bin/rails generate recording_studio_notifications_email:install
bin/rails generate recording_studio_support:install
bin/rails generate recording_studio_support:migrations
bin/rails generate recording_studio_logs:migrations
bin/rails generate recording_studio_views:install
bin/rails generate recording_studio_views:migrations
bin/rails generate recording_studio_messages:migrations
bin/rails generate recording_studio_notifications:migrations
bin/rails generate recording_studio_attachable:migrations
bin/rails generate recording_studio_trashable:migrations
bin/rails generate recording_studio_orderable:migrations
bin/rails generate recording_studio_publishable:install
bin/rails generate recording_studio_moveable:install
bin/rails generate recording_studio_accessible:migrations
bin/rails db:migrate
```

Accessible `v0.69.1` stores roles as strings (`view`, `edit`, `admin`). Set `config.access_management_actor_scope` before manage access. Run its migrations through that tag. Grant through `bootstrap_owner_access!` / `grant_access` — do not create `RecordingStudio::Access` rows. Dummy pins API `v1.31.0`. Set Accessible `admin_root_resolver` to the Studio Workspace admin root. For operations move and trash by an AdminRoot-only client, the **host** sets Trashable and Moveable hooks (Support does not). `nil` falls through to Accessible `:edit`:

```ruby
RecordingStudioTrashable.configure do |config|
  config.authorization_resolver = lambda do |actor:, recording:, **|
    RecordingStudioSupport.support_team_permission(actor: actor, recording: recording)
  end
end

RecordingStudio::Moveable.configure do |config|
  config.use_builtin_access = true
  config.authorization_hook = lambda do |actor:, source:, destination:, **|
    source_ok = RecordingStudioSupport.support_team_permission(actor: actor, recording: source)
    destination_ok = RecordingStudioSupport.support_team_permission(actor: actor, recording: destination)
    next true if source_ok && destination_ok

    nil
  end
end
```

Keep Search `default_backend = :pg_trgm`. Do not run `searchable_pgvector` for Support in this phase. `SupportPage` is already declared searchable (title weight A, body weight D). Allowlist only that model for Instant UI (`config.instant_search_models = ["RecordingStudioSupport::SupportPage"]`). Mount `RecordingStudioSearch::Engine` at `/recording_studio_search`, pin `controllers/recording_studio_search`, and `eagerLoadControllersFrom` it. Public section Instant hits `/help/sections/:slug/instant_search` (same trigram, live pages in that section). Support team section Instant hits `/admin/support/sections/:id/instant_search`. `/help?q=` searches published articles with that same trigram and loads the results frame from `/help`.

Install Active Storage if the host does not already have it. Pictures upload through the Flatpack body editor and sit in the page HTML.

The install generator mounts Support screens at `/admin/support`, public help at `/help`, and Publishable at `/`. Old `/support` bookmarks redirect to `/admin`. When an `AdminRoot` model is present, it enables `section :support`.

## SupportCenter

Set `config.parent_root_type` **before models load**. Default is `"AdminRoot"`. Hosts usually record a SupportCenter under that root during setup. The gem does not auto-create it from Admin. Creating another SupportCenter is allowed.

```
AdminRoot (config.parent_root_type)
  └── SupportCenter
        ├── SupportSection → SupportPage
        ├── SupportTicket
        └── MessageMount :support
              └── MessageGroup  (tag "support_ticket" → ticket recording)
```

```ruby
RecordingStudioSupport.configure do |config|
  config.parent_root_type = "AdminRoot"
end

admin_root = RecordingStudio.create_root_recording!(
  AdminRoot.find_or_create_by!(name: "Admin"),
  actor: Current.actor
)
center = RecordingStudioSupport::SupportCenters.for_parent(admin_root) ||
  admin_root.record(RecordingStudioSupport::SupportCenter)
RecordingStudioSupport::SupportCenters.current
RecordingStudioSupport::SupportCenters.current!
```

`Messages.to(keys: [:support], membership_locked: [:support], access: :inherited)` lives on `SupportCenter`. Do not enable it on Workspace. Register that `:support` message center with `notification_type: RecordingStudioSupport::SUPPORT_MESSAGE_RECEIVED_TYPE` so support-team notices use Support messages.

## Support pages

Register the type next to your host root and the Publishable child. Dummy uses `Workspace` for product content. Dummy also registers `AdminRoot` for Admin and `RecordingStudioSupport::SupportCenter` for help and tickets.

```ruby
RecordingStudio.configure do |config|
  config.recordable_types = [
    "Workspace",
    "AdminRoot",
    "RecordingStudioSupport::SupportCenter",
    "RecordingStudioUser::People",
    "RecordingStudioUser::Profile",
    "RecordingStudioSupport::SupportSection",
    "RecordingStudioSupport::SupportPage",
    "RecordingStudioSupport::SupportTicket",
    "RecordingStudioMessages::MessageMount",
    "RecordingStudioMessages::MessageGroup",
    "RecordingStudioMessages::Message",
    "RecordingStudioAttachable::Attachment",
    "RecordingStudioPublishable::Publishable"
  ]
  config.require_recordable_declarations = true
end
```

The page declares itself under SupportCenter and opts into the mixins. Installing the mixin gems does not turn this on for Folder or Page.

```ruby
recording_studio_recordable label: "Help section",
                            root: false,
                            allowed_parent_types: ["RecordingStudioSupport::SupportCenter"]

include RecordingStudio::Capabilities::Trashable.to
include RecordingStudio::Capabilities::Orderable.to(
  allows: ["RecordingStudioSupport::SupportPage"]
)

recording_studio_recordable label: "Support page",
                            root: false,
                            allowed_parent_types: ["RecordingStudioSupport::SupportSection"]

include RecordingStudio::Capabilities::Trashable.to
include RecordingStudio::Capabilities::Moveable.to
include RecordingStudio::Capabilities::Publishable.to(
  public_controller: "recording_studio_support/public_pages",
  public_action: :show,
  public_layout: "recording_studio/default_layout",
  path: "/help/:uuid/:slug"
)
```

Create and change pages with public helpers. Publish with Publishable's Update helper. Do not insert Recording or Event rows by hand.

```ruby
root = RecordingStudio.create_root_recording!(admin_root, actor: Current.actor)
center = RecordingStudioSupport::SupportCenters.current!
section = root.record(
  RecordingStudioSupport::SupportSection,
  parent_recording: center
) do |item|
  item.title = "Getting started"
  item.icon = "rocket-launch" # optional Heroicons name; blank skips the glyph on /help
end
page_recording = root.record(
  RecordingStudioSupport::SupportPage,
  parent_recording: section
) do |page|
  page.title = "How do I sign in?"
  page.body = "Use the email and password you were given."
end

page_recording.move_to!(new_parent: other_section, actor: current_user)

root.revise(page_recording) do |page|
  page.body = "Still stuck? Ask a teammate who already has access."
end

RecordingStudioPublishable::Services::Publishables::Update.call(
  parent_recording: page_recording,
  actor: current_user,
  attributes: { slug: "how-do-i-sign-in", status: "published" }
)

```

Authenticated screens call the same helpers. Support-team access uses `grant_access` / `authorized?` on the **admin root**. Customers read **published** pages, including noindex, that pass Views `tracking_access_action`. `indexable` / `indexable?` is for search engines only. This gem does not invent its own ACL.

Mount the screens. Public help and support forms both use Recording Studio's default layout. Mount Support **before** Admin so `/admin/support` is not swallowed by `/admin`:

```ruby
mount RecordingStudioAccessible::Engine, at: "/admin/access"
mount RecordingStudioMessages::Engine, at: "/recording_studio_messages"
mount RecordingStudioNotifications::Engine, at: "/recording_studio_notifications"
mount RecordingStudioSupport::Engine, at: "/admin/support"
recording_studio_admin_for :admin, at: "/admin", root_section: :support
mount RecordingStudioMoveable::Engine, at: "/recording_studio_moveable"
get "/help", to: RecordingStudioSupport::PublicPagesController.action(:index), as: :public_help
get "/help/messages", to: RecordingStudioSupport::UserMessagesController.action(:show), as: :help_messages
get "/help/sections/:slug", to: RecordingStudioSupport::PublicSectionsController.action(:show), as: :public_help_section
get "/help/sections/:slug/instant_search",
    to: RecordingStudioSupport::PublicInstantSearchesController.action(:show),
    as: :public_help_section_instant_search
mount RecordingStudioSearch::Engine, at: "/recording_studio_search"
mount RecordingStudioPublishable::Engine, at: "/"
get "/support", to: redirect("/admin")
get "/support/*legacy_support_path", to: redirect("/admin")
```

Declare the `/help` and `/help/sections/:slug` routes **before** the Publishable mount. Publishable also claims `/help/:uuid/:slug`, so a later section route never wins. Section URLs use a Support-owned `slug` (from the title). Old UUID bookmarks redirect to the slug URL. Support forms under `/admin/support/sections/:id` stay on recording UUIDs.

Help page opens are Recording Studio Views raw logs (`RecordingStudioViews::ViewLog`), not extra pages in the tree and not Support’s old `recording_studio_support_page_views` table. Enable `:viewable` on `SupportPage` (Support does this), mount Views, put `<%= recording_studio_track_views %>` in the shared layout **body**, and pin `recording_studio_views/collector`. Implement public `current_recording` (Views’ default resolver) so it returns the help page on the support show and on Publishable’s public renderer (`@parent_recording` / `@recording`). Public visitors need the Accessible `tracking_access_action` Views uses (`:"recording_studio_views.view"` with a public audience). After upgrade, copy leftover Support rows with `bin/rails recording_studio_support:backfill_page_views`. Do not drop the old table in 0.25.0. Schedule Logs jobs (`DailyAggregationJob`, `ReconciliationJob`, `RetentionCleanupJob`, `BackfillJob`) and `RecordingStudioViews::ReceiptCleanupJob`. Optional MaxMind geo follows the Views README.

## Public help

Logged-out people can read sections and live pages. Drafts 404.

Public `/help` with no query lists sections. `GET /help?q=` searches published articles across those sections. `Pages.for_public_sections` keeps the set to kept sections, `SupportPage.published` drops drafts, and `SupportPage.search` matches title and body with the same trigram search a section page uses. Results reuse the article cards and add the section name. A miss uses the section search empty state. A section show still lists published pages in that section that pass Accessible's view audience. `indexable` is for search engines only. Do not copy that logic.

Typing on `/help` and on a section uses Search Instant UI (`instant_search_field` + Turbo Frame `support_page_search_results`). `/help` loads that frame from `/help` itself, so there is no extra route. A section still uses its Instant path. Enter or no-JS still GET `?q=` on the same URL. The support section show uses the same Instant field against the support Instant path. The Search engine Instant endpoint is mounted for hosts. Support runs Search's own Instant `show` (actor and root included), then drops draft `SupportPage` rows. Other allowlisted models in that result stay. Search `v0.14.0` inherits the host `ApplicationController` and returns no Instant hits without an actor, so a host that requires sign-in requires it on that engine path too. Later Search also requires a root, which that `show` passes. Public section Instant stays on Support's public Instant controller and searches `SupportPage` inside the section, so a visitor does not need an Accessible grant. Admin support pages and sections table search use the same Search-backed `apply_query` helpers.

Public `/help`, a public section, and support section search use Flatpack Search at full width (`max_width: :none`). The placeholder comes from `recording_studio.support.help.search_placeholder` (English "Search support") unless the view passes `placeholder:`. Public `/help` and public section show pass `size: :lg`. Support search on the section list keeps `:md`. Direct `FlatPack::Search::Component` renders pass `round: true`. `instant_search_field` forwards `size` and `max_width` only.

**Public `/help` home** sets `content_for :title` to `public_help_title`. The default layout draws that string as the only `h1`. There is no subtitle on this page. With no query, section cards are a Grid (`cols: 3`, `gap: :lg`) of clickable Cards (`background: :default`, `border: :default`, `shadow: :sm`, `hover: :strong`, body `padding: :lg`). Each card shows an optional Heroicons glyph (section `icon` short name via Flatpack `IconComponent`) to the left of the section title and a muted **N article(s)** line (no Badge). Blank icon skips the glyph. A query replaces that grid with the article cards inside Turbo Frame `support_page_search_results` (title, body snippet, section name). Support section and page forms preview the glyph live beside the Icon field. New pages default to the parent section’s icon.

**Admin Support** is tables at `/admin`, not a `/support` list. Engine `/admin/support` redirects there. Write, preview, Publish, and trash stay under `/admin/support…`.

Public **section** show (`/help/sections/:slug`) is its own card stack — not the home `link_list` shape:

1. `flat_pack_page_nav(round: true, style: :default, back_href: /help, back_tooltip: Home)`. No Close
2. Layout `PageTitle` from `content_for :title` and `content_for :subtitle`
3. Search Instant field (`instant_search_field`), `size: :lg`, placeholder `Search in {section}…`. Results update in Turbo Frame `support_page_search_results`
4. Flatpack Grid (`cols: 1`, `gap: :lg`) of full-width Cards (`href`, `clickable: true`, `hover: :strong`, `background: :default`, `border: :default`, `shadow: :sm`) — Body padding `:lg`, title, muted plain-text snippet (~120 chars from the body; omitted when blank), Flatpack Timestamp from publish time (`publish_at`, then recording `updated_at`, then page `created_at`)
5. Optional host contact Card + secondary Button — only when `public_contact_href` is set (inside the Instant results frame so Instant updates keep it in sync), spaced below the article Grid (`mt-10`). The Button uses `data-turbo-frame="_top"` so Messages loads as a full page
6. Flatpack EmptyState when the query matches nothing or the section has no live pages — search no-results copy is `Try another keyword or {contact link}.` (underlined Flatpack Link inline, also `data-turbo-frame="_top"`; no Button slot, no bottom Card)

Public **article** show (`/help/:uuid/:slug`) ends with the same optional contact Card + secondary Button when `public_contact_href` is set (prompt via `support_public_contact_prompt` for the parent section). Public `/help?q=` with no article hits uses that same EmptyState and inline contact link. A hit list uses the contact card with "Need something else?" when no single section applies.

`RecordingStudioSupport.configuration.layout` defaults to `nil`. `nil` uses `RecordingStudio.configuration.layout`, then `"recording_studio/default_layout"`. `false` renders no layout. A String is a layout name. A callable must be keyword-only, `->(controller:) { ... }`, and return a String, `nil`, or `false`. Any other value raises `ArgumentError` from `RecordingStudio::Layout.accept`.

```ruby
RecordingStudioSupport.configure do |config|
  config.layout = nil
end
```

Support controllers call `recording_studio_layout { RecordingStudioSupport.configuration.layout }`. Do not include `RecordingStudio::UsesDefaultLayout`. Do not write `layout "recording_studio/default_layout"` in a controller. `rake recording_studio:check_layouts` fails that call.

Page chrome is `content_for :title`, optional `content_for :subtitle`, and `flat_pack_page_nav(round: true, style: :default, back_href:, back_tooltip:, anchor_href:, anchor_tooltip:)`. Action links use `register_page_nav "Label", path, role: :primary` (`:secondary` or `:destructive`). Custom HTML to the left of that button group uses `recording_studio_page_nav_right` or `content_for :page_nav_right`. `recording_studio_page_nav` and the old `:page_nav_back_*` / `:page_nav_anchor_*` slots are gone. Public section show still goes Home through `back_href`. A public article uses `anchor_icon: "home"` for the same place.

Interactive + `hover: :strong` needs a host Tailwind utilities-layer override for the border color change: Flatpack’s hover rules live in `@layer components`, but the card also applies Tailwind’s `border-[var(--card-border-color)]` utility, and utilities win on hover. Dummy’s `app/assets/tailwind/application.css` shows the override hosts should copy until Flatpack moves those hover rules.

No Published badge on public section cards (implied by indexable). Drafts stay off public `/help` lists. No Read / Open buttons. Public help uses `recording_studio/default_layout`. Point Publishable `public_layout` at that layout. Do not use `recording_studio_publishable/application`. Core puts `data-theme="rounded"` on `<html>`. Load `flat_pack/variables`, `flat_pack/application`, and `flat_pack/rich_text` before the Tailwind sheet. Declare `@layer theme, base, components, utilities` before those sheets so TipTap borders survive Tailwind preflight.

Help titles come from `RecordingStudioSupport.configure`. Support team engine defaults stay “Help” / “Find an answer.” The Admin Support hub title (`admin_help_title`) defaults to **Support**. Public default title is **Hi, how can we help?** (`public_help_subtitle` remains configurable but the shipped `/help` home does not render it). Admin section default subtitle is “Pages people use when they get stuck.” Section blurbs and the optional contact slot are host-configurable:

```ruby
RecordingStudioSupport.configure do |config|
  config.pages_path = "/admin/support"
  config.public_pages_path = "/help"
  config.help_title = "Help"
  config.help_subtitle = "Find an answer."
  config.public_help_title = "Hi, how can we help?"
  config.public_help_subtitle = "Find an answer."
  config.admin_help_title = "Support"
  config.admin_help_subtitle = "Pages people use when they get stuck."
  config.public_section_subtitle = ->(section) {
    case section.slug
    when "billing" then "Payments, invoices, and plan changes."
    end
  }
  # Default contact button points at signed-in tickets.
  config.public_contact_href = "/help/messages"
  config.public_contact_label = "Contact support"
  # Off by default. true opens signed-in Contact support in a navigable Flatpack modal.
  config.contact_modal = false
  # Parent root for SupportCenter. Set this before models load.
  config.parent_root_type = "AdminRoot"
end
```

## Tickets and Messages

Tickets own the conversation lifecycle. Each ticket is recorded under SupportCenter. `Tickets.open!` then creates one MessageGroup on the `:support` mount and tags it `support_ticket` → the ticket recording. Public `/help` stays anonymous with no composer. There is no data migration from older ticket trees.

| Screen | Path | Who |
|---|---|---|
| User list | `GET /help/messages` | Signed-in user (auth required). No chats yet renders Start a chat on this URL |
| User new | `GET /help/messages/new` + `POST /help/messages` | Signed-in user |
| User show | `GET /help/messages/:id` | Anyone with Accessible `:view` on that conversation |
| Support inbox | `GET /admin/support/messages` | A signed-in person on the support team with Accessible `:edit` on SupportCenter |
| Support ticket | `PATCH /admin/support/tickets/:id` | Same support-team gate (status) |

The support team is whoever Accessible grants `:edit` (or `:admin`) on the SupportCenter, its parent, or its admin root. There is no `User.admin` path, `messages_admin_email`, or `messages_admin_finder`. Staff still reach a ticket conversation through that inherited access, so inbox and ticket show do not require a seat. Support does not pick a staff member to own the group and does not add a ticket assignee. A customer who opens a ticket gets `:edit` on that one group. Each support-team person who replies also gets a direct `:edit` grant. `Api::Access.person?` is how Support tells a person from `RecordingStudioApi::ApiClient`. An ApiClient never joins. A joined person stays on the group. There is no un-join. A support-team actor who opens a ticket is not granted at create time. Their opening line also does not seat them. A later reply from that person does. The customer grant is enough to view, reply, mark read, reopen, and see the ticket in their list. They never need access to the admin root. The customer is the actor on the ticket's `created` event. Support-team Status sits in that thread's Messages header (`messages_panel_right_header` and `messages_panel_right_header_mobile`). A default Button dropdown shows the current status and saves on pick. It does not sit above the inbox. The header hooks stay empty for customers and for groups that are not tagged `support_ticket` on the `:support` mount. PATCH still hits `/admin/support/tickets/:id` and answers Turbo Stream so the thread stays open.

Opening a ticket runs `Tickets.open!`: record the ticket under SupportCenter, create the tagged group, and grant the customer `:edit` when they are not on the support team, in one transaction. Then it posts the first message so Messages' notify job is enqueued after that ticket is committed. If that first message fails, the ticket, group, and grant stay and the conversation has no messages. There is no cleanup. The mount is `access: :inherited`, so `create_group` seats nobody. Direct grants run inside `RecordingStudioMessages.allow_membership_change` through `Tickets::GrantEdit`. The recorded granter is an admin Accessible already holds on an ancestor (SupportCenter or AdminRoot). That person is not added to the group. A support-team opener gets no direct grant at create time. The mount `after_send` hook (`Tickets::JoinStaff`) seats a support-team person on later ticket replies. It runs inside the send transaction, so a `GrantEdit` error rolls back the reply. The mount `recipients:` hook returns `RecordingStudioMessages.granted_actors(group)` when `Tickets.tickets_by_group_id` finds a ticket for that group, and `nil` (Messages' inherited fan-out) when it does not. Messages drops the sender and skips the job when the list is empty. One live tagged group per ticket is the current product. Find the thread with `Tickets.group_recording_for(ticket)` (tag lookup). A second live group for the same ticket raises `Tickets::AlreadyExists` ("This conversation already has a chat."). `Tickets.for_actor` lists conversations the actor can `:view`. For a support-team actor that list is only tickets they created, so inherited access does not show every ticket under My tickets. Public show, reply, list messages, and mark read use `Tickets.visible_to?` (Accessible `:view` on that one group, plus “opened by this actor” for a support-team public client). Opening a ticket URL still uses `:view` on the group, so staff can open a customer's thread. The support team edits status and priority with `Tickets.update!`. That locks the ticket recording, reloads the current recordable, and revises it. One `updated` event stores the diff in `metadata["changes"]` (for example `{"status" => ["open", "resolved"]}`). A nil actor is stored on that event when Recording Studio `require_actor` is off. When `require_actor` is on, the write raises `RecordingStudio::ActorRequired`. `Tickets.open!` rejects a blank actor itself. Hosts that set `config.authorize_write` must allow these ticket creates and updates. Support does not set that hook. A nil hook allows the write. The ticket URL keeps the id it was opened with. `Tickets.find!` resolves a recording id or an older snapshot id to the current ticket, and raises `ActiveRecord::RecordNotFound` once the recording is trashed. Status values: `open` or `resolved`. A created `RecordingStudioMessages::Message` reopens a resolved ticket through `Tickets::ReopenFromCustomerMessage` and `Tickets.update!` as a trusted support-team person with Accessible `:edit` on the ticket, not as the customer and not as an ApiClient. If no such person exists, the ticket stays resolved and Rails logs a warning. That `updated` event's `actor` is the staff person, `impersonator` is the customer who replied, and `metadata` keeps `changes` plus Messages `message_id` and `message_group_id`. Support registers that handler once on `RecordingStudio.configuration.hooks.after_record` when the gem loads, so a reload does not stack it. The group is the message recording's parent and the actor is the event actor. A support-team reply does not reopen the ticket. The hook runs inside the message transaction. Priority: `low`, `normal`, `high`.

The SupportCenter `:support` mount is **membership locked** (`membership_locked: [:support]`). Ticket panels hide **+ Access** / avatars. Accessible manage, grant, update, and revoke on those conversations is denied unless wrapped in `RecordingStudioMessages.allow_membership_change`. `Tickets::GrantEdit` (was `GrantCustomerEdit`) is the Support path that uses that wrap, for the customer on open and for staff who join on reply. Hosts need an ActiveJob backend: ticket notices run in Messages `NotifyGrantedActorsJob` after commit.

Both screens render `recording_studio_messages/message_groups/message_center` only. The customer thread leaves `return_to` unset, so Messages uses the current request path and an HTML reply stays on `/help/messages/:id`. The staff inbox still passes the customer's thread path. Do not fork Flatpack Chat::Layout or Chat::Panel. Support prepends Messages `PanelHelper` so support ticket controls fill the 0.17 header slots. The panel is a Turbo frame. Support prepends Accessible's access button so "+ Access" uses `data-turbo-frame="_top"` and the access page loads in full. Each screen opens with a Flatpack PageTitle (`Your Support HQ` for the customer list, `Support messages` for the support team). The customer list has no subtitle. When the signed-in person has no chats, `/help/messages` renders the Start a chat form on that URL, backs to `/help` with the Home label, and hides the list's Start a chat action. `/help/messages/new` and a failed create after chats exist still back to the list. The show page labels the back control with that same list title. Neither page passes a close/anchor href. Flatpack PageNav adds Close only when the request has a local `return_to`. Keep `data-theme="rounded"` on `<html>` and add Tailwind `@source` lines for Messages views.

`public_contact_href` defaults to `/help/messages`. Logged-out visitors who click Contact hit sign-in.

`contact_modal` defaults to `false`. Full-page `/help/messages` stays as it is. Set `contact_modal = true` to mount a navigable Flatpack modal (`support_contact_modal`, id `support-contact`) on public help pages. Signed-in Contact support keeps the `/help/messages` href and opens that modal for the chat list and Start a chat form. Opening a chat, including after a successful create, leaves the modal and loads `/help/messages/:id` as a full page. A failed create stays on the modal form. Signed-out clicks still use the full-page sign-in flow. Frame requests send `Turbo-Frame: support-contact-screen`. Hosts that want Contact support on other pages can render `<%= support_contact_modal %>` in the layout or `recording_studio/_default_layout_body_end`. Include `RecordingStudioSupport::ApplicationHelper` when the host layout does not already. Eager-load `controllers/recording_studio_support`.

When `public_section_subtitle` is blank or the callable returns blank, the section show uses `Find answers in {title}.`

Public `/help` and `/help/sections/:slug` call Publishable `seo_head_tags`. The layout prints one `<title>`, meta description, canonical, Open Graph, and robots tag. Canonical and `og:url` use the clean help or section path, even when `?q=` is present. A search page sends `noindex,follow`. `/help` uses `public_help_subtitle` as the description. A section uses `PublicSection.subtitle_for`.

When the host loads Recording Studio Sitemaps, Support registers `:support_help` after prepare. The source offers the public help index and each kept section that has at least one published article. Empty and trashed sections stay out. Paths come from the host `public_help_path` and `public_help_section_path` helpers, then `public_pages_path`. Each loc goes through `RecordingStudioSitemaps::AbsoluteUrl.call`. Support does not add `recording_studio_sitemaps` to its gemspec.

Public show is Publishable's published route (`/help/:uuid/:slug`). The layout title uses `support_page_chrome` with the calendar day via `support_page_updated_on` as the subtitle (not the page `description`, and not relative “N ago”). Under that, a left-aligned Flatpack Badge shows the section title (stock `size: :lg`, wrapped in `w-fit` so it stays an inline chip). The badge is not a link. Long-form body renders through `FlatPack::Content::Component` (`class: "mt-8 mb-8 pb-8"`) so article type uses the kit 18px reading scale. `support_page_body_html` still sanitizes and remaps images, lists, and tips inside that wrapper. Inline pictures are lifted out of wrapping `<p>` tags into full-width `<figure>` / `<img>`. Body `ol`/`ul` render through Flatpack `List` with dense spacing and prose-tight list rows (Flatpack `List::Item` padding is skipped so steps are not spaced like interactive nav); wrap tip copy in `blockquote` so nested lists still go through Flatpack (tip text uses the same surface content color as the article). `support_public_page_seo` fills the layout SEO slots through `publishable_head_tags(layout_slots: true)`. The document `<title>` uses the saved SEO title when one is set, otherwise the page title, including when the page has no publishable record. Meta description prefers the saved SEO description, then the page `description`, then plain text from the body (HTML stripped, entities decoded, max 160 characters). There is no Related list. PageNav backs to the section (or `/help`) and offers Home to `/help` (no Close). No live banner, no sign-in alert, no Edit, trash, or Access. Do not wrap the title stack or body in an extra card.

Support preview unpublished pages on the authenticated show at `/admin/support/:id`. That is the same support team screen, not a second preview app. Support show keeps Publishable QuickActions (Draft, a scheduled date, or Published) and an icon-only trash control in the PageTitle row. Publish now, Schedule, Unpublish, Preview or View, SEO, and Social live in that menu. It does not show a Pictures gallery.

The body editor is Flatpack `TextArea` with `rich_text: true`, `preset: :content`, and `uploads: { url: uploads_path }`. That upload endpoint is the same contract as ContentEditor (`upload_url` posts a file and returns `{ "url": "..." }`). `Body.sanitize` keeps `img` (`src`, `alt`). Support forms also take an optional plain **Description** summary above Body.

## Admin Support

Support operations live on an **admin root**, not `user.admin?`. Grant Accessible access on that root. Enable the Support section:

```ruby
class AdminRoot < ApplicationRecord
  recording_studio_recordable label: "Admin", root: true, shared: false
  RecordingStudio.enable_capability(:accessible, on: self)
  include RecordingStudioAdmin::AllowsAdminSections

  recording_studio_admin_sections do
    section :support
  end
end
```

```ruby
mount RecordingStudioAccessible::Engine, at: "/admin/access"
recording_studio_admin_for :admin, at: "/admin", root_section: :support

RecordingStudioAccessible.bootstrap_owner_access!(
  recording: RecordingStudio.create_root_recording!(admin_root, actor: first_support_user),
  actor: first_support_user
)
```

The section is a hub with **Support pages**, **Support sections**, **Open tickets**, **Time to close**, and **Help page views**. It shows a page-count number, plus Metrics widgets for oldest open ticket age in days (0 when no tickets are open), average time to resolve, and help page views over time. Oldest open ticket opens that table of `status: open` rows, oldest first. Time to close and Help page views open matching screens with a chart and a table. Those two screens keep Date range and Group by inline (not in the filter modal). Date range bounds the rows; group by buckets the chart by day, week, or month. The Help page views hub widget hides x-axis labels. It does not show See every page or Latest pages. The pages table lists every page, draft or live, with search, Published/Draft, section, **Edit** and **Move** on each row, and **New page** at the top. The sections table has search, a **Count** column (`1` / `2` for every kept page in that section), **Edit**, and **New section**. That count is a Family Admin `column`, not a custom cell. Public Help lists still show published counts only. Edit and New open the existing Support forms (`/admin/support/new`, `/admin/support/:id/edit`, `/admin/support/sections/new`, `/admin/support/sections/:id/edit`). Those forms use Save and Cancel as two Flatpack Buttons in one row. Move opens Moveable. The tables skip the default “Table data” heading and row count. Owner page preview stays read-only aside from the publish dropdown and trash. Do not put Edit on the owner preview.

Who can create, revise, publish, and trash is spelled out in [docs/process-flows.md](docs/process-flows.md). Access stays Accessible on the **admin root**, not per page and not via workspace-only `:edit`. Logged-out people and workspace editors without an AdminRoot grant cannot use `/admin/support`.

## JSON API

Support gemspec-depends on `recording_studio_api` `>= 1.31.0`, `< 2.0`. It registers **public** page list, show, and search, plus ticket open/list/show, and **operations** SupportCenter (`index` / `show` / `create`) plus section reads and writes and ticket list/show/update. Output fields are typed hashes. Operations `SupportPage` `operations:` include those writes so MCP `describe` matches `PATCH`. Public page and ticket registrations pass `auto_capability_actions: false`, so publish, unpublish, move, and trash stay on operations. Those actions declare the JSON they return so OpenAPI and MCP list the fields. API 1.22.0 through 1.31.0 publish that schema. Support does not pass `target: :public_published`.

Full contract for hosts and AI agents: **[docs/api.md](docs/api.md)** (auth, fields, search, examples). Design notes: [docs/api-plan.md](docs/api-plan.md).

Public keeps `GET support_pages` and `GET support_pages/:id`, plus ticket `GET`/`POST support_tickets`. Pages use `:view` on the workspace that owns the page, or on the admin root. Admin-root readers see drafts. Workspace-only readers see published pages that pass the Accessible view audience, including a published page with no indexable URL. Tickets authorize `access_grant.authorize!` `:view` on the grant scope (signed-in HTML). The opener is the grant actor. Another person's ticket is `404`. Public reply and mark-read declare `required_role: :view` with `scope_id: false`, which Recording Studio API 1.21.7 requires before boot.

SupportCenter list/show/create, section list/show, and nested section-page reads live on `/recording_studio_api/apis/operations/v1/…` and authorize Accessible `:view` on the **admin root** (`can_view_as_support_team?`). Writes (`create` / `update` / trash / move / publish / unpublish) stay on operations and still need AdminRoot `:edit` on the person **and** on the token grant (`access_grant.authorize!`). HTML `authorize_support!(:edit)` does not see a grant. Ticket list/show and ticket-message list on operations use that same admin-root `:view` check. Ticket update, close, reply, and mark-read still need `:edit` on **SupportCenter** through `access_grant.authorize!`, the same support-team gate as `SupportTicketsController`. A public token is rejected there. An operations actor without that role is `403`.

Bearer token: public `POST /recording_studio_api/oauth/token`; operations `POST /recording_studio_api/apis/operations/oauth/token` (`client_credentials`), then `Authorization: Bearer …`.

| Method | Path |
| --- | --- |
| `GET` | `/recording_studio_api/api/v1/support_pages` |
| `GET` | `/recording_studio_api/api/v1/support_pages/:id` |
| `GET` | `/recording_studio_api/api/v1/support_page_search` |
| `GET` | `/recording_studio_api/api/v1/support_tickets` |
| `GET` | `/recording_studio_api/api/v1/support_tickets/:id` |
| `POST` | `/recording_studio_api/api/v1/support_tickets` |
| `GET` | `/recording_studio_api/api/v1/support_ticket_messages/:id` |
| `POST` | `/recording_studio_api/api/v1/support_ticket_reply/:id` |
| `POST` | `/recording_studio_api/api/v1/support_ticket_mark_read/:id` |
| `GET` | `/recording_studio_api/api/v1/support_ticket_unread_count` |
| `GET` | `/recording_studio_api/apis/operations/v1/support_tickets` |
| `GET` | `/recording_studio_api/apis/operations/v1/support_tickets/:id` |
| `PATCH` | `/recording_studio_api/apis/operations/v1/support_tickets/:id` |
| `GET` | `/recording_studio_api/apis/operations/v1/support_ticket_messages/:id` |
| `POST` | `/recording_studio_api/apis/operations/v1/support_ticket_reply/:id` |
| `POST` | `/recording_studio_api/apis/operations/v1/support_ticket_mark_read/:id` |
| `GET` | `/recording_studio_api/apis/operations/v1/support_ticket_unread_count` |
| `GET` | `/recording_studio_api/apis/operations/v1/support_centers` |
| `GET` | `/recording_studio_api/apis/operations/v1/support_centers/:id` |
| `POST` | `/recording_studio_api/apis/operations/v1/support_centers` |
| `GET` | `/recording_studio_api/apis/operations/v1/support_sections` |
| `GET` | `/recording_studio_api/apis/operations/v1/support_sections/:id` |
| `GET` | `/recording_studio_api/apis/operations/v1/support_sections/:parent_id/pages` |
| `GET` | `/recording_studio_api/apis/operations/v1/support_sections/:parent_id/pages/:relationship_id` |
| `POST` `PATCH` `DELETE` | `/recording_studio_api/apis/operations/v1/support_sections` |
| `POST` `PATCH` `DELETE` | `/recording_studio_api/apis/operations/v1/support_sections/:parent_id/pages` |
| `POST` `PATCH` `DELETE` | `/recording_studio_api/apis/operations/v1/support_pages` |
| `POST` | `/recording_studio_api/apis/operations/v1/support_pages/:id/actions/move` |
| `POST` | `/recording_studio_api/apis/operations/v1/support_pages/:id/actions/publish` |
| `POST` | `/recording_studio_api/apis/operations/v1/support_pages/:id/actions/unpublish` |
| `PATCH` | `/recording_studio_api/apis/operations/v1/support_pages/:id/actions/update_publishable` |
| `GET` | `/recording_studio_api/apis/operations/v1/metrics` |
| `GET` | `/recording_studio_api/apis/operations/v1/metrics/support_tickets/open` |
| `GET` | `/recording_studio_api/apis/operations/v1/metrics/support_tickets/oldest_open_age` |
| `GET` | `/recording_studio_api/apis/operations/v1/metrics/support_tickets/by_status` |
| `GET` | `/recording_studio_api/apis/operations/v1/metrics/support_tickets/by_priority` |
| `GET` | `/recording_studio_api/apis/operations/v1/metrics/support_tickets/opened` |
| `GET` | `/recording_studio_api/apis/operations/v1/metrics/support_tickets/avg_time_to_resolve` |
| `GET` | `/recording_studio_api/apis/operations/v1/metrics/support_pages/total` |
| `GET` | `/recording_studio_api/apis/operations/v1/metrics/support_page_views/over_time` |

Support registers those metrics with Recording Studio Metrics. The host exposes them once:

```ruby
RecordingStudioMetrics::Api.register!(api: :operations)
```

The support team with AdminRoot `:view` can read them. A public token or a non-admin operations token is denied. `support_pages.total` counts live page recordings (`Admin::Queries.kept_page_recordings`), not SupportPage snapshots. Ticket metrics count the current snapshot of each ticket recording (joined to `recording_studio_support_tickets` on `recordable_id`, type `RecordingStudioSupport::SupportTicket`, `Recording.kept`). A revised ticket counts once. `support_tickets.oldest_open_age` is the age in seconds of the oldest open ticket, from the recording's `created_at` (`value` omitted when there are none). `support_tickets.opened` buckets that same open time. Results use the Metrics cache (default 5 minutes), so the age can lag by up to that TTL.

`group_by` (Metrics 0.3): `support_tickets.open` accepts `group_by=priority`; `support_tickets.opened` accepts `group_by=status` or `group_by=priority` with `from`/`to`/`interval`. Groups with fewer than 5 tickets fold into `other`, so groups plus `other` equal the total. `oldest_open_age`, `by_status` and `by_priority` take no `group_by`. Ticket list endpoints do not add metric filters. The catalog lists `group_by`, `min_group_size`, `date_range`, `timezone` and `freshness` for each metric.

`support_tickets.avg_time_to_resolve` (unit `seconds`) is the mean of `resolved_at` minus the recording's `created_at` for tickets in the `resolved` status, bucketed by `resolved_at`, with `from`/`to`/`interval`. Later snapshots do not move the open time. A bucket with no resolutions is `null`, not 0. It accepts `group_by=priority` (the same queue grouping and 5-ticket fold as `open`). A reopened ticket clears `resolved_at` and counts again from its next resolution. There are no filters, as above.

`support_page_views.over_time` (unit `views`) counts Views raw logs for `RecordingStudioSupport::SupportPage` (one per signed-in or public page show) by `created_at`, with `from`/`to`/`interval`. Identifier, unit, and series shape are unchanged. Views are not de-duplicated by visitor, and there is no `group_by` or filter, so no viewer or page identity is exposed. Daily summaries (`RecordingStudioViews::DailyViewSummary`) are for Logs aggregation, not this public metric.

`GET support_page_search?q=` on public uses `Pages.for_root` / `SupportPage.search` and customer-visible published pages (Accessible view audience), so drafts stay out and a published page with no indexable URL stays in. Search Instant engine hits still drop non-`indexable` `SupportPage` rows. `GET support_pages?q=` still uses `Pages.for_root` and still shows drafts to a support-team token. There is no `GET support/search`. Instant UI is not used. Public list, show, and search share the group Support Pages. Scalar still labels the page collection Support Page. Public tickets use the tag and group Support Ticket. Ticket message endpoints use that same tag and group. Operations types stay on the tag Support, so trash actions stay in Support Trash.

Recording Studio MCP is optional. When the host loads MCP 0.45.2, `RecordingStudioSupport::McpCopy.register!` registers named tools. Include them on each named server:

```ruby
RecordingStudioMcp.register_server(:public, api: :public) do
  include_tools(*RecordingStudioSupport::McpCopy.tool_names(api: :public))
end
RecordingStudioMcp.register_server(:operations, api: :operations) do
  include_tools(*RecordingStudioSupport::McpCopy.tool_names(api: :operations))
end
```

`open_support_ticket` still creates the ticket, tagged conversation, and first message. Send `subject` and `body`. New tickets start at `normal` priority. A sent `priority` is ignored. On API 1.22 the input has no `parent_id` and a sent `parent_id` is ignored. On an older API the description still says to leave `parent_id` blank. Support files the ticket under the support centre. Later replies use `reply_to_support_ticket` with that ticket recording id. Operations servers also get `destroy_support_page` (trash a help page through `Pages.trash!`), `reorder_support_section_pages` and `move_support_page_position` (order the pages in a section), `close_support_ticket`, which resolves that ticket, and Support catalog metric names (`support_tickets-open` and the rest of `McpCopy::OPERATIONS_METRIC_NAMES`). `create_support_page` and `update_support_page` describe `body` as sanitized HTML and list `Body::TAGS`. `list_support_tickets` `q` matches the subject and ignores case. `filter[status]` is `open` or `resolved`. `filter[priority]` is `low`, `normal`, or `high`. Those metric names are not `register_tool` targets. None of that is on the public server. Dummy does not pin MCP.

Do not add a Support `ApiController`. Domain writes stay `Pages` / `Sections` / `Tickets`. Public anonymous browse stays `/help`.

Dummy pin. API 1.31 types every output field and drops `api:` from `ProvisionApiClient`.

```ruby
gem "recording_studio_api", ">= 1.31.0", "< 2.0", github: "bowerbird-app/RecordingStudio_api", tag: "v1.31.0"
```

```bash
bin/rails generate recording_studio_api:install
bin/rails generate recording_studio_api:migrations
bin/rails db:migrate
```

Enable `:api_access_point` (with `:accessible`) on roots that hold API keys. Dummy does this on `Workspace` and `AdminRoot`. Mount the engine. Provision two clients if you want the same split dummy uses: admin-root `:edit` for support-team writes, workspace `:view` for read-only help.

Details: [docs/api.md](docs/api.md).

## Internationalization

The gem ships **English only** in `config/locales/en.yml`. Keys nest under `recording_studio.support.*`:

```ruby
t("recording_studio.support.help.search_placeholder")
t("recording_studio.support.contact.label")
t("recording_studio.support.messages.title")
```

Screen copy calls `Copy.t` or `support_t`. `Copy.defaulted` follows the locale when host config is still the English default. The key is the third argument (`help.title`, `help.subtitle`, `contact.label`). `config/i18n-tasks.yml` tells i18n-tasks about those calls. Ticket status and priority labels (`messages.statuses.*`, `messages.priorities.*`) are shared by the customer thread and the support inbox status menu. The Support messages preference uses `recording_studio.support.notifications.support_message_received.label` and `recording_studio.support.notifications.support_message_received.description`. The notice uses `title`, `body`, and `trigger` under that same key. English title is "New support message". `body` is `"%{body}"`. Notifications shows those strings in the viewer's locale. Historical rows that still store `recording_studio.support.notifications.message_received.*` keep those older keys.

Hosts own other languages. Copy `recording_studio.support.*` into `config/locales/<locale>.yml` and list that locale in `config.i18n.available_locales`. Do not add `RecordingStudio_Internationalization` as a dependency of this gem — it is optional on the host (the dummy uses it to switch English/French).

`public_help_title`, `public_help_subtitle`, `public_contact_label`, `public_section_subtitle`, and Search `placeholder:` still override the locale when the host sets custom text. A host that leaves the English default follows I18n.

Help article titles and bodies, section names, and other support-written database content are data. This gem does not translate them. Support team screens are translatable. The site-admin hub stays English. Page and section editors, the support inbox, upload errors, and validation messages use the same `recording_studio.support.*` keys.

## Dummy host

`test/dummy/` is a host that proves the gem. It is not the product.

Dummy credentials (`test/dummy/config/credentials.yml.enc`) are encrypted with the shared RecordingStudio_* development master key. Set `RAILS_MASTER_KEY` or put that key in `test/dummy/config/master.key` (gitignored). Keep the encrypted file; do not generate a per-repo dummy key.

Public and support help pages use `recording_studio_layout`. A nil setting selects Core 7.15.0's `recording_studio/default_layout`. Dummy does not copy that layout. Core sets `<html>` `lang` and `data-theme="rounded"`. Dummy's `_default_layout_before` puts the language selector in the top nav right slot, `_default_layout_head` loads the content-editor sheet, and `_default_layout_body_end` calls `recording_studio_track_views`. Flatpack stylesheets load before Tailwind. Support screens and Admin Support screens keep that chrome only. Dummy does not inject Sign out or Root Switchable into the top nav (including dummy host pages, `/admin/support`, `/help`, and `/admin`). Access can stay on Admin. Do not put a login button there. Sign-in uses the Users gem (`recording_studio_user` `v0.33.0`): email at `/users/sign_in`, password at `/users/sign_in/password`. The auth shell is `recording_studio_user/auth` inside `recording_studio/default_layout`, with `html data-theme="rounded"`. Help-page edit boots Flatpack's TipTap `TextArea` (`rich_text: true`, `preset: :content`, image upload). Dummy Stimulus registers `flat-pack--tiptap` on first paint. Support controllers are pinned with `preload: false`, so they are not modulepreloaded on every page. Dummy still calls `eagerLoadControllersFrom("controllers/recording_studio_support", application)`, which loads icon preview on section and page forms. The dummy switches English and French with Recording Studio Internationalization. Article titles and seeded bodies stay in the language they were written.

| Field    | Value           |
|----------|-----------------|
| Email    | admin@admin.com |
| Password | Password        |

Dummy kit pins:

| Gem | Pin |
|-----|-----|
| Recording Studio | `v7.15.0` |
| Accessible | `v0.69.1` |
| Admin | `v2.19.0` |
| Attachable | `v0.31.0` |
| Messages | `v0.60.0` |
| Notifications | `v0.32.2` |
| Notifications Email | `v0.5.4` |
| Users | `v0.33.0` |
| Trashable | `v1.0.1` |
| Orderable | `v0.10.0` |
| Publishable | `v1.15.1` |
| Icons | `v0.4.0` |
| Moveable | `v6.0.0` |
| Search | `v0.14.0` |
| Root Switchable | `v0.16.0` |
| Logs | `v0.8.0` |
| Views | `v0.14.0` |
| Metrics | `v0.9.0` |
| Cache | `v0.7.0` (dummy only; Users and Root Switchable rate limiting) |
| API | `v1.31.0` (gemspec `>= 1.31.0`, `< 2.0`). Typed output fields. Public `root_type` is `Workspace`. Operations `root_type` is `AdminRoot`. Needs Recording Studio `>= 7.7.0`, Accessible `>= 0.50.0`, and `config/recording_studio_api.yml`. |
| Internationalization | `v0.3.0` (dummy only; not a Support gemspec dependency) |
| FlatPack | `0.5.12` |
| ViewComponent | `4.19.0` |

```bash
cd test/dummy
bin/rails db:setup
bin/dev
```

Then open `/help` without signing in. Search the lists with `?q=`. Switch English/French with the compact language control in PageNav. Sign-in for Admin and support forms is Users gem two-step login. Dummy uses Flatpack's built-in `rounded` theme on `<html data-theme="rounded">` for Users auth, public help, support forms, and Admin. For `/admin`, pick **Admin** in the top workspace control first — Recording Studio Admin checks that the current root is the admin root. Edit, Move, and New live on the Admin tables. Forms and preview open under `/admin/support`. Old `/support` links redirect to `/admin`.

Seeds three sections: **Billing**, **Developers**, and **Getting started**, each with a Heroicons icon (`credit-card`, `code-bracket`, `rocket-launch`). Live articles inherit that section icon by default, include a short `description`, multi-section HTML bodies, and inline images where helpful (**How do I sign in?** and **How do I update payment details?**). **How do I change my password?** stays a draft under Getting started. Billing and Developers keep multiple/live pages for section lists.

## Cloud Agent boot

`.cursor/install.sh` runs at Cloud Agent Build. If `RAILS_MASTER_KEY` is set in the environment, it writes gitignored `test/dummy/config/master.key` so dummy credentials decrypt. It runs `.cursor/fetch-skills.sh` last. To load a new pack, rebuild with Draft off. See [Cursor skills in Cloud Agents](docs/cursor-skills.md).

## Engine internals

This README is the product. The dummy app is a host that proves the gem.
