# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.47.0] - 2026-12-23

Support team notices use a dedicated admin notification type. Messages keeps its own `:message_received` registration.

### Added
- `RecordingStudioSupport::SUPPORT_MESSAGE_RECEIVED_TYPE` (`:support_message_received`) registers with `audience: :admin`, `category: :messages`, `scope: :root`, `default_channels: %i[in_app email]`, and `available_channels: %i[in_app email push]`. English copy lives under `recording_studio.support.notifications.support_message_received`. The settings label is "Support messages".

### Changed
- Support no longer re-registers `RecordingStudioMessages::MESSAGE_RECEIVED_TYPE`. Messages keeps `:message_received` with `category: :messages`, `default_channels: [:in_app]`, and `audience: :user`.
- `recording_studio_messages` is `>= 0.60.0`, `< 2.0`. `recording_studio_notifications` is `>= 0.32.0`, `< 2.0`. Dummy and development pin Messages `v0.60.0`, Notifications `v0.32.2`, and Accessible `v0.69.1` because Messages 0.60 requires Accessible `>= 0.69.1`.
- Dummy copies the Messages 0.50–0.60 migrations for public-contact sends, blank conversation titles, client tokens, and public-contact IP attempts. Support itself adds no migration. Notifications 0.25–0.32 needs no new dummy migration.

### Upgrade notes
- Bump to `0.47.0`. There is no Support migration.
- Install Messages `>= 0.60.0` and Notifications `>= 0.32.0`. Dummy uses Messages `v0.60.0` and Notifications `v0.32.2`. Messages 0.60 requires Accessible `>= 0.69.1`. Copy any Messages migrations the host has not run since 0.49. Notifications 0.32 needs no migration.
- Add `notification_type: RecordingStudioSupport::SUPPORT_MESSAGE_RECEIVED_TYPE` to the `register_message_center` call for `SUPPORT_MOUNT_KEY` in the same bump. Without that option, support-team notices fall back to Messages `:message_received` (in-app only).
- `audience: :admin` badges the Support messages row and hides it from notification settings unless the recipient has Accessible `:view` on `AdminRoot`. Customers continue receiving `:message_received_personal` ("Your messages").
- Existing `:message_received` preferences are not copied to `:support_message_received`.
- Keep `recording_studio.support.notifications.message_received.*` in host locales so historical rows that stored those keys still render. Copy the new `support_message_received` keys into each host locale.

## [0.46.0] - 2026-12-23

Public `/help` and section pages emit search tags. When Sitemaps is loaded, Support registers the help index and kept sections that have a published article.

### Added
- `/help` and `/help/sections/:slug` fill the default layout SEO slots and emit title, meta description, canonical, Open Graph, and robots tags. Canonical and `og:url` stay on the clean path when `?q=` is present. Search pages send `noindex,follow`.
- When `RecordingStudioSitemaps` is loaded, Support registers `:support_help`. The source offers the public help index and each kept section with at least one published article. Empty and trashed sections stay out. Paths follow the host `public_help_path` and `public_help_section_path` helpers, then `public_pages_path`. Each loc goes through `RecordingStudioSitemaps::AbsoluteUrl.call`.
- Public article heads use `publishable_head_tags(layout_slots: true)`. A page with no saved SEO description still gets the page description or a body excerpt. A page with no publishable record still gets a document title.

### Changed
- `recording_studio_publishable` is `>= 1.15.0`, `< 2.0`. Dummy and development pin `v1.15.1`.

### Upgrade notes
- Bump to `0.46.0`. There is no Support migration.
- Install Publishable `>= 1.15.0`. Dummy uses `v1.15.1`. Hosts that copied `public_page_seo_helper` should drop the Nokogiri parse and call `publishable_head_tags(layout_slots: true, parent_recordable:, description:)`.
- Sitemaps stays optional. Add `recording_studio_sitemaps` in the host if you want `/help` and non-empty sections in `/sitemap.xml`. Support does not add that gem to its gemspec.
- Hosts that overrode `public_pages/index` or `public_sections/show` should call `seo_head_tags` with the clean help or section path and pass `robots: "noindex,follow"` when `q` is present.

## [0.45.0] - 2026-12-21

`/help` search returns published articles. Search fields use Flatpack's own styling.

### Changed
- `GET /help?q=` searches published articles by title and body across kept sections and renders those articles. A blank query still shows the section grid. Drafts and trashed articles stay out. Typing updates the same results frame section search uses, loaded from `/help`.
- `FlatPack::Search::Component` no longer gets inline `--search-*` overrides. Direct renders pass `round: true`.

### Upgrade notes
- Bump to `0.45.0`. There is no Support migration.
- Hosts that overrode `public_pages/index` should show article cards when `q` is present and keep the section grid when it is blank.
- Delete copied `--search-input-*` and `--search-padding-*` overrides. `instant_search_field` still accepts `size` and `max_width` only.

## [0.44.0] - 2026-12-21

Signed-in Contact support can open in a navigable Flatpack modal. The default stays the full-page `/help/messages` flow.

### Added
- `config.contact_modal` (default `false`). When `true` and `public_contact_href` is `/help/messages`, public help pages mount `support_contact_modal` at Flatpack `size: :md`. Signed-in Contact support keeps its `href` and opens that modal. Signed-out clicks still go through sign-in as a full page.
- `UserMessagesController` renders `/help/messages` and `/help/messages/new` into the modal screen when the request `Turbo-Frame` is `support-contact-screen`. Empty inbox Cancel closes the modal. Start a chat pushes. New-chat Cancel goes back. A failed create stays on the form. List rows and a successful create leave the modal and open `/help/messages/:id` as a full page. A signed-out frame request breaks out to sign-in.
- Hosts can also call `support_contact_modal` from their layout or `_default_layout_body_end` for site-wide Contact support buttons.

### Upgrade notes
- Bump to `0.44.0`. There is no Support migration.
- Leave `contact_modal` unset to keep today's full-page contact flow. To opt in, set `RecordingStudioSupport.configure { |c| c.contact_modal = true }`. Pin Flatpack `>= 0.5.12` for `navigable` modals. Eager-load `controllers/recording_studio_support` so Contact support can keep the href fallback.

## [0.43.7] - 2026-12-20

Customers no longer pick ticket priority. New chats and public API/MCP opens start at `normal`. Staff still change priority on operations screens and the operations API.

### Changed
- The customer Start a chat form no longer shows a Priority dropdown. `POST /help/messages` ignores a posted `priority` and opens the ticket at `normal`.
- Public `POST /support_tickets` and MCP `open_support_ticket` accept `subject` and `body` only. A sent `priority` is ignored. Operations `PATCH /support_tickets/:id`, `filter[priority]`, the admin Open tickets screen, and ticket metrics still use priority.

### Upgrade notes
- Bump to `0.43.7`. There is no Support migration.
- Customer forms and public clients that sent `priority` on open now get a `normal` ticket. Staff still set `low`, `normal`, or `high` through operations update.

## [0.43.6] - 2026-12-20

A signed-in person with no support chats sees the new chat form on `/help/messages`.

### Changed
- `GET /help/messages` with no chats renders the Start a chat form on that URL. Back and Cancel go to `/help`. The list's Start a chat action stays hidden on that form. A failed `POST /help/messages` with no chats keeps Back and Cancel on `/help`. People who already have chats still see the list, and `/help/messages/new` still backs to `/help/messages`.

### Upgrade notes
- Bump to `0.43.6`. There is no Support migration.
- Hosts that overrode the empty `/help/messages` list should expect the new chat form instead of the "No support chats yet" empty state. `/help/messages/new` is unchanged.

## [0.43.5] - 2026-12-20

Operations page reads return the current publishing and SEO snapshot. Public page reads stay the same.

### Added
- Operations API page list, show, create, update, and nested section pages return `status`, `slug`, `publish_at`, `unpublish_at`, `time_zone`, `seo_title`, `seo_description`, `canonical_url`, `meta_robots`, `social_title`, `social_description`, `social_image_attachment_recording_id`, `publishable_recording_id`, and `public_url`. Those values match the Publishable snapshot. A page with no saved publishing settings returns `status` `draft` and blank values. `just_published` stays on publish, unpublish, and update-publishing action responses.

### Upgrade notes
- Bump to `0.43.5`. There is no Support migration.
- Operations clients and MCP `show_support_page` / `list_support_pages` now receive the publishing and SEO fields. Public page list, show, and search stay `title`, `description`, `icon`, and `body`.

## [0.43.4] - 2026-12-20

Operations can update a support page's publishing and SEO settings. Public help pages print those saved tags. Automatic excerpts put a space between blocks.

### Added
- Operations API pages allow Publishable `update_publishable`. Operations MCP names that action `update_support_page_publishing`. The tool can change slug, schedule, SEO, and social fields. `publish_support_page` still only publishes. The public API and public MCP do not expose this action.

### Fixed
- The public help page head prints saved Publishable canonical, robots, social image, social title, and social description. The document title uses the saved SEO title when one is set. Meta description prefers the saved SEO description. Core 7.15.0's default layout prints `<title>`, `og:title`, `og:description`, `og:type`, `og:url`, and one `og:site_name`.
- `Body.plain_text` puts a space between adjacent blocks, so a paragraph followed by a heading no longer runs together. Snippets and automatic meta descriptions use that text.

### Upgrade notes
- Bump to `0.43.4`. There is no Support migration.
- Require Recording Studio `>= 7.15.0`, `< 8.0`. Public help pages set Core's `:document_title`, `:og_title`, `:og_description`, `:og_type`, and `:og_url` slots. Keep `content_for(:title)` for the visible heading.
- Operations MCP `include_tools(*RecordingStudioSupport::McpCopy.tool_names(api: :operations))` now includes `update_support_page_publishing`. It is not on the public server.
- A host that still copies Recording Studio's default layout should read those same slots with `recording_studio_layout_content`, as Core 7.15.0 documents. Hosts that use Core's layout need no layout copy.

## [0.43.3] - 2026-12-20

The public help article section badge sits on the left, under the title and updated date.

### Changed
- The section badge on a public help article is left-aligned with the title and body. It stays a plain Flatpack badge under the layout title and updated date.

### Fixed
- Dummy lockfile updates `jwt` to `3.3.1` and `omniauth` to `2.4.3` so Bundler Audit passes.

### Upgrade notes
- Bump to `0.43.3`. There is no Support migration. No host action.

## [0.43.2] - 2026-12-17

`:message_received` offers Push in Notification preferences. It stays off until someone turns it on.

### Added
- Support's `:message_received` registration sets `available_channels` to `%i[in_app email push]`. `default_channels` stays `%i[in_app email]`.

### Upgrade notes
- Bump to `0.43.2`. There is no Support migration. No host action. People can enable Push for Message received in Notification preferences.

## [0.43.1] - 2026-12-17

The staff page trash button matches the PageNav back button.

### Fixed
- The icon-only trash button on the staff page show view no longer passes `size: :sm` to `FlatPack::Button::Component`. Flatpack 0.3.8 made `:sm` smaller than the PageNav back button, which is `:md`. The trash button uses the button default, medium.

### Upgrade notes
- Bump to `0.43.1`. There is no Support migration. No host action.

## [0.43.0] - 2026-12-16

Support output fields declare a type for Recording Studio API 1.31.0.

### Changed
- Page, section, and ticket `output_keys` are typed hashes. Page description, icon, and body are nullable strings. Section icon is a nullable string. Ticket status is `open` or `resolved`. Ticket priority is `low`, `normal`, or `high`. `resolved_at` is a nullable `date-time` string.
- The gemspec depends on `recording_studio_api` `>= 1.31.0`, `< 2.0`.

### Upgrade notes
- Bump to `0.43.0`. There is no Support migration.
- Hosts need Recording Studio API `>= 1.31.0`. Declare `root_type` on every API. This dummy binds public to `Workspace` and operations to `AdminRoot`. `ProvisionApiClient` no longer takes `api:`. The access point's root type picks the API. A workspace access point cannot hold an operations client.

## [0.42.6] - 2026-12-15

Customer new and show ticket pages keep a back arrow. Close appears only when the request has a local `return_to`.

### Fixed
- `/help/messages/new` and `/help/messages/:id` still pass `back_href` to the ticket list. They no longer pass `anchor_href`. Flatpack PageNav fills Close from a safe inbound `return_to` (Rails `url_from`). No param, or an external URL, means no X.

### Upgrade notes
- Bump to `0.42.6`. There is no Support migration.

## [0.42.5] - 2026-12-14

Ticket lists can filter and search. Page body tells MCP which HTML tags it keeps. Section page order has named tools.

### Added
- `list_support_tickets` applies `filter[status]` (`open`, `resolved`) and `filter[priority]` (`low`, `normal`, `high`). `q` matches the subject and ignores case. `sort` is still `subject` or `created_at`. The list schema advertises only those two filters, with those enums, and documents `q` as a case-insensitive subject search.
- `create_support_page` and `update_support_page` describe `body` as sanitized HTML and list `Body::TAGS`.
- Operations MCP names `reorder_support_section_pages` and `move_support_page_position` for the existing section reorder and move-position actions.

### Upgrade notes
- Bump to `0.42.5`. There is no Support migration.
- Operations MCP `include_tools(*RecordingStudioSupport::McpCopy.tool_names(api: :operations))` now includes `reorder_support_section_pages` and `move_support_page_position`. They are not on the public server.
- Ticket list clients can send `q` and `filter[status]` or `filter[priority]`. Any other filter key is `invalid_input`.

## [0.42.4] - 2026-12-14

Staff headings keep apostrophes, and Advanced settings uses the bordered collapse.

### Fixed
- The dummy default layout keeps HTML safety when it strips a `content_for` title or subtitle. `content_for` already escapes the string. `SafeBuffer#strip` returns a plain string, and PageTitle escaped that string again, so `you'd` rendered as `you&#39;d`. Staff screens pass those strings through `support_page_chrome`, including the new-page subtitle.
- The page form Advanced settings block uses `FlatPack::Collapse::Component` with the default border. `border: false` is the borderless variant: no border, no horizontal padding, and no rounding.

### Upgrade notes
- Bump to `0.42.4`. There is no Support migration.
- A host that copied Recording Studio's default layout and calls `.strip` on `content_for(:title)` or `content_for(:subtitle)` should keep the stripped string HTML-safe when that buffer was safe. The stock Recording Studio layout still strips in a way that escapes twice. This dummy fork does not.
- Page forms no longer pass `border: false` to Collapse.

## [0.42.3] - 2026-12-08

Declared Support response schemas still publish on Recording Studio API 1.28.0.

### Fixed
- API 1.28.0 still reads a declared 200 `application/json` schema with `RecordResponseSchema.explicit_schema`. `response_docs_supported?` stays true. Lookup `output_schema` still uses that schema.
- API 1.28.0 adds optional `target: :public_published` on `register_endpoint` and `register_capability_action`. Support does not pass `target:`. Handlers, inputs, and access checks are unchanged.
- The development Gemfile and the dummy Gemfile already allow `recording_studio_api` `>= 1.22.0`, `< 2.0`. Neither file caps the gem below 1.28.0. API stays off the Support gemspec.

### Upgrade notes
- Bump to `0.42.3`. There is no Support migration.
- Hosts on API 1.22.0 through 1.26.5 still publish a declared schema through private `Lookup#documented_schema`. Hosts on API 1.27.0 or 1.28.0 publish it through `RecordResponseSchema.explicit_schema`.
- Leave Support registrations without `target:`. `target: :public_published` is an API 1.28 opt-in for a published recording in another root. Support does not use it.
- Development and the dummy stay on API `v1.22.0`. API 1.26.0 and later require `root_type` on every API, remove `api_management_authorization_required`, and drop `api:` from `ProvisionApiClient`. This dummy still provisions an operations client on a workspace access point, so the pin stays.

## [0.42.2] - 2026-12-08

OpenAPI and MCP lookup list Support response fields on Recording Studio API 1.27.0.

### Fixed
- Declared response schemas register when the loaded API can publish a 200 `application/json` schema. API 1.22.0 through 1.26.5 do that with private `Lookup#documented_schema`. API 1.27.0 does it with `RecordResponseSchema.explicit_schema`. An API with neither keeps the previous registration and still boots.

### Upgrade notes
- Bump to `0.42.2`. There is no Support migration.
- Hosts on API 1.22.0 or later, including 1.27.0, see those fields in OpenAPI and in Lookup `output_schema`. Handlers, inputs, and access checks are unchanged.
- Development and the dummy stay on API `v1.22.0`. API 1.26.0 requires `root_type` on every API and drops `api:` from `ProvisionApiClient`. This dummy still provisions an operations client on a workspace access point, so the pin stays.

## [0.42.1] - 2026-12-08

OpenAPI and MCP docs list the fields Support actions return.

### Fixed
- Search, ticket close, and ticket message actions declare a JSON response schema. Page, section, center, and ticket show, create, and update declare the recording fields too. An API that does not read `openapi` `responses` keeps the previous registration.

### Upgrade notes
- Bump to `0.42.1`. There is no Support migration.
- Hosts that show OpenAPI or MCP docs see response fields for those Support actions. Handlers, inputs, and access checks are unchanged.

## [0.42.0] - 2026-12-07

Ticket notices go to the conversation's direct members, not everyone who can see the inbox. Staff who reply join that group.

### Changed
- `recording_studio_messages` is `>= 0.49.0`, `< 2.0`. Development and the dummy pin Messages `v0.49.0`. Notifications stays `>= 0.25.0`, `< 2.0` (Messages 0.49 needs Notifications `>= 0.25.0`, `< 1`).
- The SupportCenter `:support` mount keeps `access: :inherited` and `membership_locked: [:support]`. It now sets Messages `recipients:` and `after_send:` on `Messages.to`. Those hooks apply only when `Tickets.tickets_by_group_id` finds a ticket for the group. A non-ticket group on the same mount keeps Messages' inherited notices (`recipients:` returns `nil`) and does not seat staff. Chat composer, public reply, operations reply, and `Tickets.open!` all go through those hooks. Support does not fork Chat::Layout or Chat::Panel.
- For a ticket group, `recipients:` is `RecordingStudioMessages.granted_actors(group)` (direct Accessible grants). Messages drops the sender. An empty list notifies nobody and does not enqueue a job. A customer who cannot `:view` the conversation root still gets a notice as Messages `:message_received_personal`. Staff who can view that root still get Support's `:message_received`.
- `Tickets::GrantCustomerEdit` is gone. `Tickets::GrantEdit` is the one grant helper for the customer on open and for staff who join on reply. Hosts that called `GrantCustomerEdit` must call `GrantEdit`. Both paths use `RecordingStudioMessages.allow_membership_change` and `RecordingStudioAccessible.grant_access`. Open still skips a support-team actor, so a staff opener is not a direct member after `open!`. A later reply from that person joins them.
- `Tickets::JoinStaff` runs from `after_send` inside the send transaction. A `GrantEdit` error rolls back the reply. It joins a person actor for whom `Messages.support_team_actor?` is true. It uses `Api::Access.person?` so an ApiClient never joins. It locks the group recording, re-checks `access_recordings_for_actor`, and skips a duplicate grant. There is no un-join and no ticket assignee.
- Who can open the inbox or a ticket is unchanged. Staff still inherit `:view` / `:edit` from SupportCenter.

### Upgrade notes
- Bump to `0.42.0`. There is no Support migration.
- Install Messages `0.49.0` or newer. Run an ActiveJob backend. Notices run in `NotifyGrantedActorsJob` after commit. Inline `:async` is enough in development. Production needs a worker.
- Replace `Tickets::GrantCustomerEdit` with `Tickets::GrantEdit`. The old constant is removed, not aliased.
- A customer message on a ticket notifies only people already seated on that conversation. Before any staff reply, that set is the customer, so nobody is notified. Each staff person who replies is seated and is then notified on later customer messages. If seating that person fails, the reply is rolled back with it. Untagged groups on `:support` still fan out to inherited viewers.

## [0.41.1] - 2026-12-07

Faster ticket open and reply lookups. Recipients stay everyone who can see the conversation.

### Changed
- `Tickets.open!` records the ticket, tagged group, and customer grant in one transaction, then posts the first message. Messages' `after_commit` notify runs after that ticket is committed, not as a nested callback inside the open transaction. A failed group or grant still rolls back the ticket. If the first message fails after that commit, the ticket, group, and grant stay and the conversation has no messages. There is no cleanup. Subject and body are still checked first.
- Public ticket show, reply, list messages, and mark read authorize that one conversation with Accessible `:view` on the tagged group (`Tickets.visible_to?`). They no longer load every group the actor can see through `viewable_group_recordings`. A support-team public client still only sees tickets that client opened. Ticket list is unchanged.
- Support does not pass `recipients` into Messages. Recipients stay Messages `NotifyGrantedActors` (`lib/recording_studio_messages/services/notify_granted_actors.rb` lines 39–57): inherited mounts use `RecordingStudioAccessible.actors_with_access` on the group. The SupportCenter mount is `access: :inherited` (`app/models/recording_studio_support/support_center.rb` line 16). Staff are not seated on the group, so narrowing to seated members would skip the support team. Inbox visibility is unchanged.

### Upgrade notes
- Bump to `0.41.1`. There is no Support migration.
- Ticket notices still go to everyone with effective `:view` on the conversation, including inherited staff. Group-only recipients need a Messages option; Support does not add one.

## [0.41.0] - 2026-12-04

Message-received notices take their title, body, and trigger from registration.

### Changed
- Support still registers `:message_received`. Messages 0.47.0 also registers that type, with in-app as the only default channel, and skips its register when the type is already present. Support's register replaces the type and keeps email as a default channel. Scope stays `:root`.
- The register passes `title_key`, `body_key`, `trigger_key`, `params` (`conversation` and `body`), and `sample_params` for both names. Those are the params Messages passes to `notify_each`. Support does not call `notify`.
- English title is "New message". The body is the message line (`%{body}`). The trigger is "Sent when someone sends a message in a conversation you can open."
- `recording_studio_notifications` is `>= 0.25.0`, `< 2.0`. `recording_studio_messages` is `>= 0.47.0`, `< 2.0`. Development and the dummy pin Notifications `v0.25.0` and Messages `v0.47.0`.
- The dummy pins `image_processing` `~> 2.0` (2.2.2). 1.14.0 is covered by GHSA-jm85-wxjw-3vv5 and GHSA-v99p-m5vm-fqqc. The patched line starts at 2.0.3, and `~> 1.2` cannot install it.

### Upgrade notes
- Drain queued notify and fan-out jobs before you deploy. A queued job that still includes `title_key` raises. There is no Support migration and no data migration.
- Bump to `0.41.0`. Install Notifications `0.25.0` or newer and Messages `0.47.0` or newer.
- Copy `title`, `body`, and `trigger` under `recording_studio.support.notifications.message_received` into each host locale. Keep `%{body}` in `body`.

## [0.40.1] - 2026-12-03

Docs sidebar grouping and Support Ticket wording.

### Changed
- Public page OpenAPI `tags` and `tag.group` are `Support Pages`. Operations pages stay in `Support`. Tool titles such as Create support page are unchanged. Scalar still labels the page collection Support Page.
- Ticket message operations use `PUBLIC_TICKET_TAG` (`Support Ticket`) for both `tags` and `tag.group`. The Support Messages group is gone. Tool names are unchanged.
- Support Ticket type docs and Open support ticket include `if you have a question. Open a support ticket` once each, from the shared type text.

### Upgrade notes
- Bump to `0.40.1`. There is no Support migration.
- Docs clients that listed message tools under Support Messages now find them under Support Ticket. Public page list, show, and search sit under Support Pages.

## [0.40.0] - 2026-12-03

Message-received preference text comes from this gem's locale.

### Changed
- `:message_received` registers `label_key` and `description_key`. The English strings live in `config/locales/en.yml` under `recording_studio.support.notifications.message_received`. Notifications renders them in the viewer's locale.
- `recording_studio_notifications` is `>= 0.23.0`, `< 2.0`. `recording_studio_messages` is `>= 0.45.0`, `< 2.0`. Development and the dummy pin Notifications `v0.23.0` and Messages `v0.45.0`. Messages 0.45.0 stores each notice as translation keys. Support does not call `notify`.
- Customer and staff threads render Messages `message_center` instead of `desk`. The height local is `message_center_height_class`. The thread frame id is `messages-message-center-panel`.

### Upgrade notes
- Bump to `0.40.0`. There is no Support migration.
- Install Notifications `0.23.0` or newer and Messages `0.45.0` or newer. Run `bin/rails generate recording_studio_notifications:migrations`, then `bin/rails db:migrate`. Migration `20261203010000` deletes every notification, delivery, and reply. Preference rows stay. `down` is irreversible.
- Copy `recording_studio.support.notifications.message_received.label` and `recording_studio.support.notifications.message_received.description` into each host locale. English is "Message received" and "A new message arrived in a conversation you can see."

## [0.39.4] - 2026-12-01

Support team screens follow the host locale.

### Changed
- Page and section editors, the support inbox, upload errors, flashes, validation messages, and the page body placeholder use `recording_studio.support.*` through `Copy.t` / `support_t`. English is unchanged. Dummy French covers the new keys. The site-admin hub stays English.

### Upgrade notes
- Bump to `0.39.4`. No Support migration. Re-pin the gem. Hosts that translate Support should copy the new page, section, inbox, upload, icon, forbidden, action, and error keys from `config/locales/en.yml`.

## [0.39.3] - 2026-12-01

The staff inbox status menu follows the ticket status translations.

### Fixed
- The staff inbox status menu uses `recording_studio.support.messages.statuses.*`, the same keys as the customer thread. English stays "Open" and "Resolved".

### Added
- `config/i18n-tasks.yml` so i18n-tasks sees `Copy.t`, `support_t`, and the key argument of `Copy.defaulted`. Dynamic `messages.statuses.*` and `messages.priorities.*` labels count as used.

### Upgrade notes
- Bump to `0.39.3`. No Support migration. Re-pin the gem. Hosts that translate `messages.statuses.*` now see those strings on the staff inbox status menu. English is unchanged.

## [0.39.2] - 2026-12-01

Customer `/help/messages` list is titled "Your Support HQ".

### Changed
- The signed-in list title and document title are "Your Support HQ". The list has no subtitle. The start button is "Start a chat", the empty state is "No support chats yet", the new-chat heading is "Start a chat", and the back link uses the list title. A second live thread says "This conversation already has a chat." The old `messages.subtitle` key is gone. Routes, the staff inbox, and admin screens are unchanged.

### Upgrade notes
- Bump to `0.39.2`. No Support migration. Re-pin the gem. Hosts that translate `recording_studio.support.messages.title` should update that string and drop `messages.subtitle`.

## [0.39.1] - 2026-12-01

Customer help-thread replies stay on the customer's thread.

### Fixed
- A customer follow-up on `/help/messages/:id` returns to that thread. The composer no longer sends the staff inbox path, which returned 403 for customers on an HTML submit.

### Upgrade notes
- Bump to `0.39.1`. No Support migration. Re-pin the gem. No other host step.

## [0.39.0] - 2026-11-30

The oldest-open-ticket admin widget shows age in days.

### Changed
- The oldest-open-ticket admin widget value is age in days: a float rounded to 1 decimal, a whole number as an integer, and `0` when no tickets are open. `metadata[:unit_label]` is `"days"`. The operations metric stays seconds. Open-ticket and time-to-close tables still show waiting time as `5h` or `2d`.

### Upgrade notes
- Bump to `0.39.0`. No Support migration. Re-pin the gem. No other host step. The hub card no longer shows strings such as `5d 3h`.

## [0.38.15] - 2026-11-30

Operations MCP `update_support_section` asks for the section recording id once.

### Changed
- The operations MCP/API description for `update_support_section` says what a SupportSection is, that this tool updates it, and to pass the section recording id once. Title and icon still go at the root, not nested under attributes. It does not repeat the shared type blurb or the create `parent_id` guidance.

### Upgrade notes
- Bump to `0.38.15`. No Support migration. Re-pin the gem. No other host step.

## [0.38.14] - 2026-11-27

Public help articles load, and section icons must be real FlatPack names.

### Fixed
- Public article show uses the host routes `public_help_section_path` and `public_help_path`. Publishable renders that template on its own controller, so `support_public_section_path` was a missing route helper. The back control goes to the section. Publishable's published controller also includes Support helpers.
- Section and page `icon` is validated on save against `FlatPack::Heroicons.fetch` (the same lookup FlatPack's icon component uses, including its name map). Blank stays allowed. An unknown name such as `book` is `invalid_input` and names the icon.

### Changed
- Operations MCP `destroy_support_page` description drops the sentence about an ops API client. The rest is punctuated as full sentences. No Access, grant, or role wording.

### Upgrade notes
- Bump to `0.38.14`. No Support migration. Re-pin the gem. No other host step. Rows that already stored an unknown icon still fail on `/help` until they are revised.

## [0.38.13] - 2026-11-27

Operations MCP names `destroy_support_page` for the existing operations trash handler.

### Added
- Operations `McpCopy.tool_names(api: :operations)` includes `destroy_support_page`. That tool is the named MCP surface for operations `DELETE …/support_pages/:id`, which already calls `Access.authorize_edit!` then `Pages.trash!` (the same trash as web admin). It is not on the public server. Restore, purge, and Trashable `trash_support_page` names stay off this gem.

### Upgrade notes
- Bump to `0.38.13`. No Support migration. Re-pin the gem. Operations MCP `include_tools(*RecordingStudioSupport::McpCopy.tool_names(api: :operations))` now includes `destroy_support_page`. No other host step.

## [0.38.12] - 2026-11-26

Delegated OAuth on Recording Studio API 1.23.0 or later: a `:view` token cannot write help even when the person has `:edit`.

### Fixed
- `Access.authorize_edit!` also calls `access_grant.authorize!(recording: admin_root, role: :edit)`. That covers top-level help create, which HandlerGuard skips for custom handlers. App-only (`client_credentials`) tokens were already refused. A missing grant is denied. HTML still uses `authorize_support!`.

### Upgrade notes
- Bump to `0.38.12`. No Support migration. Re-pin the gem. No other host step.

## [0.38.11] - 2026-11-26

An invalid ticket priority on open or update is a validation error built from `SupportTicket::PRIORITIES`.

### Fixed
- Public `open_support_ticket` / `POST …/support_tickets` and operations `update_support_ticket` / `PATCH …/support_tickets/:id` reject an unknown `priority` (for example `urgent`) with `invalid_input`. The message is `priority must be` plus `SupportTicket::PRIORITIES` joined with `or` (`low, normal or high`). `Tickets.open!` and `Tickets.update!` raise that `ArgumentError` before the enum assignment. The API handlers still map it through `TicketAccess.invalid_input!`. Other errors stay as they were. Close does not take `priority`.
- Operations ticket show owns its id lookup through `TicketAccess.find_recording!` (`Tickets.find!`), so a SupportTicket id and a recording id both resolve. It no longer depends on API `ScopedRecording.find!` / `Lookup.routed!`, which only matched recording ids. Authorization is still `TicketAccess.authorize_read!`. Operations update uses the same `find_recording!` lookup inside the handler; the API only allows `owns_scoping` on reads, so PATCH still requires a recording id.

### Upgrade notes
- Bump to `0.38.11`. No Support migration. Re-pin the gem. No other host step. Clients that sent a bad priority already failed; they now get `invalid_input` instead of a server error.

## [0.38.10] - 2026-11-26

Customer replies reopen resolved tickets under a host write policy, view-only staff can read tickets, customers see published noindex help, and operations MCP `tool_names` includes Support metrics.

### Fixed
- A requester reply on a resolved ticket still posts through `RecordingStudioMessages.send_message` (the same path as the web composer). The after-record reopen calls `Tickets.update!` as a trusted support-team person with Accessible `:edit` on the ticket, not as the customer. That `updated` event keeps the person as `actor`, stores the customer on `impersonator`, and adds Messages `message_id` / `message_group_id` beside `metadata["changes"]`. An ApiClient or other non-person `:edit` holder is not used. If no support-team person can edit, the ticket stays resolved and Rails logs a warning. Host `authorize_write` that only grants the customer `:edit` on the conversation no longer swallows the reopen.
- Operations ticket list/show and ticket-message list/unread-count authorize Accessible `:view` on the admin root through `TicketAccess.authorize_read!`. Ticket update, close, reply, and mark-read still need SupportCenter `:edit`.
- Customer help list, show, search, and public Instant in a section use published pages plus Views `tracking_access_action` through Accessible `authorized_action?`. Published noindex pages now show to customers. `SupportPage.indexable` stays on Search Instant engine hits.
- Operations `McpCopy.tool_names(api: :operations)` includes Support metric names (`support_tickets-open` and the rest of the Support catalog). Catalog metrics stay off `register_tool`. A host that already splat that list can drop its own Support metric names.

### Upgrade notes
- Bump to `0.38.10`. No Support migration. Re-pin the gem. Operations MCP `include_tools(*RecordingStudioSupport::McpCopy.tool_names(api: :operations))` now includes Support metrics. Drop any host copy of those names. No other host step.

## [0.38.9] - 2026-11-24

Public open-ticket create passes `parent: :server` when the loaded Recording Studio API accepts that keyword. An older API keeps the 0.38.8 registration.

### Fixed
- Public `SupportTicket` create passes `parent: :server` only when `register_resource_handler` accepts `parent:`. On API 1.22.0 the catalog, the OpenAPI create schema, and the MCP `open_support_ticket` input omit `parent_id`. A sent `parent_id` is ignored. `TicketOpen` still calls `Tickets.open!`, which parents the ticket on the current SupportCenter. The conversation stays on that centre's `:support` mount.
- On an older API, create registers the same way as 0.38.8. The MCP open description still says to leave `parent_id` blank. Boot does not pass the unknown keyword.

### Changed
- Development and dummy bundles pin Recording Studio API `v1.22.0` so this repo exercises the server-parent path. API stays off the Support gemspec. A host can stay on its current API.

### Upgrade notes
- Bump to `0.38.9`. No Support migration. A host that keeps its current `recording_studio_api` has no other step. Open-ticket behaviour matches 0.38.8 until the API accepts `parent:`.
- Only if you upgrade `recording_studio_api` to 1.22.0 (`>= 1.22.0`, `< 2.0`): that gem requires Recording Studio `>= 7.7.0` and Accessible `>= 0.50.0`, and Admin `>= 2.19.0` when Admin is loaded. Add `config/recording_studio_api.yml` (API 1.22 calls `config_for` and Rails raises when the file is missing). Run `bin/rails generate recording_studio_api:migrations` and migrate. That migration adds nullable `owner_type` and `owner_id` on `recording_studio_api_api_clients`. Bump Notifications to `>= 0.19.5` and Users to `>= 0.33.0` if those gems still register a non-GET endpoint with `scope_id: false` and no `required_role`. With that API, do not send `parent_id` when opening a ticket. Support files it under the current SupportCenter. The development bundle also pins Attachable `v0.31.0` and Publishable `v1.1.0`, because `v0.28.0` and `v0.18.1` require API `< 1.0`.

## [0.38.8] - 2026-11-24

MCP open-ticket input matches the server, and operations can close a ticket.

### Fixed
- `open_support_ticket` registers an input schema with `subject` and `body` required and `priority` optional. `priority` is the `SupportTicket::PRIORITIES` enum (`low`, `normal`, `high`). The schema does not include `parent_id`. The tool description says to leave `parent_id` blank, because Recording Studio MCP 0.45.2 still adds that field for a non-root create.
- The public ticket open body uses that same enum. The body Support registers does not list `parent_id`. Recording Studio API 1.2.1 still inserts `parent_id` into the published create schema.

### Added
- Operations MCP tool `close_support_ticket`. It takes the ticket recording id and resolves the ticket through `Tickets.update!`, the same write as `update_support_ticket`. Staff need Accessible `:edit` on the SupportCenter. Closing a resolved ticket returns the ticket unchanged. A later requester reply still reopens it. The tool is not on the public server.

### Upgrade notes
- Bump to `0.38.8`.
- No Support migration. Re-pin the gem. No other host step.
- Operations MCP servers that include `RecordingStudioSupport::McpCopy.tool_names(api: :operations)` gain `close_support_ticket`. Public tool lists are unchanged.
- `POST /recording_studio_api/apis/operations/v1/support_ticket_close/:id` is the operations endpoint that tool calls. It is not on the public API.

## [0.38.7] - 2026-11-23

Public ticket reply and mark-read declare `required_role: :view` so a host on Recording Studio API 1.21.7 can boot.

### Fixed
- Public `POST support_ticket_reply/:id` and `POST support_ticket_mark_read/:id` pass `required_role: :view` with `scope_id: false`. API 1.21.7 raises at boot when a non-GET endpoint sets `scope_id: false` and omits `required_role`. `:view` is the role `TicketAccess.authorize_view!` already requires on the grant scope. Ticket membership and the Accessible checks on the conversation stay in the handlers.
- GET `support_ticket_messages/:id` stays without `required_role`. API 1.21.7 exempts GET. `GET support_ticket_unread_count` does not set `scope_id: false`. Operations message routes set `recordable_type` and do not set `scope_id: false`.

### Upgrade notes
- Bump to `0.38.7`.
- No Support migration.
- Who can reply or mark a ticket read is unchanged. A ticket owner with `:view` on the grant scope, and staff on the operations API, still can. Another person still cannot.

## [0.38.6] - 2026-11-23

Named MCP tools for Support, plus ticket-message API endpoints keyed by the ticket recording id.

### Added
- `RecordingStudioSupport::McpCopy` registers named MCP tools when the host loads Recording Studio MCP 0.45.2 (`register_tool` / `register_type`). The gem still does not depend on MCP. Hosts pass `RecordingStudioSupport::McpCopy.tool_names(api: :public)` or `api: :operations` into `include_tools`.
- Public tools: `list_support_pages`, `show_support_page`, `search_support_pages`, `list_support_tickets`, `show_support_ticket`, `open_support_ticket`, plus the four Support Messages tools.
- Operations tools: `list`/`show`/`create_support_center`; `list`/`show`/`create`/`update_support_section`; `list`/`show`/`create`/`update_support_page`; `move_support_page`, `publish_support_page`, `unpublish_support_page`; `list`/`show`/`update_support_ticket`; plus the same four Support Messages tools. Trash, restore, purge, and access grants stay on Trashable and Accessible.
- Ticket message API on public and operations: `GET support_ticket_messages/:id`, `POST support_ticket_reply/:id`, `POST support_ticket_mark_read/:id`, `GET support_ticket_unread_count`. These wrap Messages `message_recordings`, `send_message`, `mark_read`, and `viewable_group_recordings`. They do not place the Messages `:support` preset. A requester reply reopens a resolved ticket through the existing after-record hook. The paths stay off `support_tickets/:id` because the API treats that prefix as the ticket resource.
- MCP docs: Support types use named tools (`register_type` / `register_tool`). The four message tools use the OpenAPI group Support Messages. Public ticket list/show/open stay in the group Support Ticket.

### Upgrade notes
- Bump to `0.38.6`.
- No Support migration.
- Add Recording Studio MCP `~> 0.45.2` in the host if you want named Support tools, then `include_tools(*RecordingStudioSupport::McpCopy.tool_names(api: :public))` on the public server and the operations list on the operations server. Dummy does not pin MCP (it would force API, Admin, and Oauth floors this dummy is not on).
- Ticket message routes are new: `GET support_ticket_messages/:id`, `POST support_ticket_reply/:id`, `POST support_ticket_mark_read/:id`, `GET support_ticket_unread_count`. They are not nested under `support_tickets/:id`, because the API treats that prefix as the ticket resource.

## [0.38.5] - 2026-11-18

Help icons render as inline SVG from FlatPack 0.2.0. The section and page icon fields preview that SVG from the server.

### Changed
- Section and page icon previews render `FlatPack::Shared::IconComponent` in the HTML. Typing a name loads `GET /admin/support/icon_preview` into a Turbo Frame. The frame uses the same Accessible `:edit` check as the form.
- Public `/help` section icons use the same component, so the glyph is in the first response.
- Dummy and development Gemfiles pin FlatPack `v0.2.0`. The gemspec floor is `flat_pack >= 0.2.0`, `< 1.0`.
- The dummy importmap no longer pins `flat_pack/heroicons`.

### Upgrade notes
- Bump to `0.38.5` and pin FlatPack `v0.2.0` or newer, below `1.0`. The floor moved from `0.1.376` because icon paths are drawn on the server. FlatPack 0.1 renders an empty SVG and the old `flat-pack--icon` controller is gone.
- No Support migration.
- Remove a host pin for `flat_pack/heroicons` or `heroicons.js` if you copied the old dummy importmap. Nothing in Support imports that file.
- Icon preview stays on `recording-studio-support--icon-preview`. Keep the Support controller pin and `eagerLoadControllersFrom`.

## [0.38.4] - 2026-11-18

Public Support docs put page list, show, and search in one group, and tickets in their own.

### Changed
- Public SupportPage list, show, and `GET support_page_search` use the tag Support Page, in the group Support. Public SupportTicket list, show, and open use the tag and group Support Ticket. The public registrations no longer share the tag Support, so that empty group is gone. Operations registrations keep the tag Support, so `tag_suffix` Trash still reads as Support Trash.
- Public pages stay list, show, and search. Create, update, move, and trash stay off the public API. Public ticket create, list, and show stay owner-only. Search stays published pages only (`SupportPage.indexable`).

### Upgrade notes
- Bump to `0.38.4`.
- No Support migration.
- Public ticket routes are unchanged. Docs clients that looked for public tickets under the group Support now find them under Support Ticket. Page list, show, and search stay together under Support Page.

## [0.38.3] - 2026-11-18

Public Support is list, show, and search. Publish, unpublish, move, and trash stay on the operations API.

### Changed
- Public SupportPage and SupportTicket pass `auto_capability_actions: false`. The public API no longer registers publish, unpublish, update publishing, move, trash, restore, purge, or list trash. A missing token was already `401` and a signed-in public token was already `404`, so no public client was completing those calls. After this release a signed-in public token receives `404` or `422`. Operations registrations are unchanged.
- Public `GET /recording_studio_api/api/v1/support_page_search` searches published pages with `Pages.for_root` and `SupportPage.indexable` (pg_trgm). Drafts and trashed pages stay out of the result, including for a support-team token. The OpenAPI and MCP title is Search support pages, in the group Support.

### Upgrade notes
- Bump to `0.38.3`.
- No Support migration.
- Public clients that looked up those capability actions should call them on the operations API. `GET support_pages?q=` is unchanged. Published-page search is `GET support_page_search?q=`.

## [0.38.2] - 2026-11-18

Support controller pins no longer emit `modulepreload` links. The modules stay in the import map, and `eagerLoadControllersFrom` still imports them.

### Changed
- `config/importmap.rb` pins `app/javascript/recording_studio_support/controllers` with `preload: false`.
- Module names stay under `controllers/recording_studio_support`. `eagerLoadControllersFrom("controllers/recording_studio_support", application)` still imports them.

### Upgrade notes
- Bump to `0.38.2`.
- No Support migration.
- If the host `config/importmap.rb` pins that same directory, add `preload: false` on that pin. Importmap draws the host file after the engine file, so a later pin replaces the engine pin and turns `modulepreload` back on. Hosts that do not pin it again only bump.

## [0.38.1] - 2026-11-17

Support API and MCP docs name each operation with an action-first title. Pages, sections, centers, and tickets stay in the group Support. Trash actions use the group Support Trash.

### Changed
- Resource operations set `title` and `summary` together: List support pages, Show support page, Create support page, Update support page, Trash support page, and the same shape for sections, centers, and tickets. Opening a ticket is Open support ticket.
- Capability actions set a per-type title. Publish support page and Unpublish support page stay Support's even when the shared action title is Publish press kit. Trash titles are Restore support page, Trash support section, Purge support trash, and List support trash, not Trash - Restore.
- Trash actions set `tag_suffix` to `Trash`. MCP 0.36.4 appends that to the type tag, so those tools sit in Support Trash. Page, section, and center actions stay in Support. The per-type title is what MCP shows, including Publish support page and Unpublish support page.
- Trash actions are tagged Support Trash on the API document. Page, section, center, and ticket operations stay in Support.

### Upgrade notes
- Bump to `0.38.1`.
- MCP docs need `recording_studio_mcp` `~> 0.36.4` once that version is tagged. This release does not pin the unreleased branch. Routes, auth, draft privacy, and handlers are unchanged.
- No Support migration.

## [0.38.0] - 2026-11-16

Widen Recording Studio gemspec caps. Floors stay on the last tested minor. Dummy pins are unchanged.

### Changed
- Each `recording_studio` and `recording_studio_*` gemspec dependency is `>= X.Y.0` and a major cap. No `~>` and no floor-only requirement.
- 0.x dependencies cap at `< 2.0`. Core stays `< 8.0`. Admin stays `< 3.0`. Moveable is `>= 5.0.0`, `< 7.0`.
- Publishable floor is `>= 0.18.0`. Notifications Email stays `>= 0.5.4` and caps at `< 2.0`.
- Flatpack, Rails, and ViewComponent are unchanged. Development and the dummy keep their GitHub tags.

### Upgrade notes
- Bump to `0.38.0`.
- Hosts may resolve a later 1.x of a 0.x Recording Studio dependency, Moveable 6.x, and Publishable from `0.18.0`. Notifications Email still starts at `0.5.4`. The tested tags in the dummy stay the same.
- No Support migration.

## [0.37.0] - 2026-11-16

Recording Studio API 0.26 scopes every route id before the handler runs.

### Changed
- Operations writes for help page update, destroy, move, and publish, and for ticket update, read `context.recording`. The API resolves that id through the AdminRoot token and checks the recordable type. A foreign id, a wrong type, or a trashed id is `404` and the handler does not run.
- Move still takes the destination in the body. The handler scopes that section through the same grant.
- Public help page show and public ticket show pass `owns_scoping: true`. Public page show returns a published page in the current support centre. A draft, or a page in another centre, is not found.
- Root and dummy Gemfiles require `recording_studio_api` `>= 0.26.0`, `< 1.0`, and pin tag `v0.26.0`. API stays off the Support gemspec.

### Upgrade notes
- Bump to `0.37.0`. Require Recording Studio API `>= 0.26.0`, `< 1.0` (tag `v0.26.0`).
- Provision operations clients on the admin root. A workspace-scoped token cannot update, move, publish, or destroy a help page or ticket.
- Notifications, Messages, and Users still register `:id` paths without `recordable_type` or `scope_id: false`. Copy `test/dummy/config/initializers/recording_studio_api_sibling_scope.rb` until those gems declare it. API 0.26 will not boot without that declaration.
- No Support migration.

## [0.36.0] - 2026-11-15

Require Recording Studio 7.

### Changed
- Gemspec requires `recording_studio` `>= 7.0`, `< 8.0`.
- Open floors: Messages `>= 0.30.0`, `< 1.0`; Moveable `>= 5.0`, `< 6.0`; Accessible `>= 0.44.0`, `< 1.0`; Admin `>= 2.16.0`, `< 3.0`; Attachable `>= 0.28.0`, `< 1.0`; Metrics `>= 0.9.0`, `< 1.0`; Notifications `>= 0.18.0`, `< 1.0`; Notifications Email `>= 0.5.4`, `< 1.0`; Orderable `>= 0.10.0`, `< 1.0`; Publishable `>= 0.18.1`, `< 1.0`; Search `>= 0.14.0`, `< 1.0`; Trashable `>= 0.17.0`, `< 1.0`; Views `>= 0.14.0`, `< 1.0`; Flatpack `>= 0.1.376`, `< 1.0`.
- Development and the dummy pin Recording Studio `v7.0.0`, Accessible `v0.44.0`, and Search `v0.14.0`.
- Roots are created with `create_root_recording!(recordable, actor:)`. `root_recording_for` only finds.
- Dummy `authorize_write` allows the write. It does not set `allow_unauthorized_writes`.
- Metrics and staff access use `access_recording_resolver`. Admin 2.16 dropped `site_admin_recording_resolver`.
- Dummy drops the kept-sql bridge. API `v0.24.0` calls `RecordingStudio.kept_sql`.
- Dummy pins puma `8.1.0` and msgpack `>= 1.8.7`.
- Dummy sets Users `minimum_password_length` to 8 so seeds and tests keep the password `Password`. Users 0.30 defaults to 12.
- Help search passes `unscoped: true`. Search 0.14 requires an actor and a root, or that flag. The section, center, or published list already limits the rows.
- Seeds record each person's profile with that person as the actor. Recording Studio 7 requires an actor for the People root.
- Accessible 0.44 bootstraps an owned root. A support center grant uses `grant_access` from that root's admin.
- Dummy sets Accessible `admin_root_resolver` to the Admin root. Site-wide Support screens need that recording.
- Help search calls the view helper `instant_search_field`. Search 0.14 no longer puts that helper on the engine routes.
- Dummy also pins Logs `v0.8.0`, Root Switchable `v0.16.0`, and Internationalization `v0.3.0`, the published tags that accept core 7.

### Upgrade notes
- Bump to `0.36.0`. Require Recording Studio `>= 7.0`, `< 8.0` (tag `v7.0.0`) and Search `>= 0.14.0`, `< 1.0` (tag `v0.14.0`).
- Create a root with `RecordingStudio.create_root_recording!(recordable, actor:)`. `root_recording_for` returns nil when that recordable has no root.
- Set `config.authorize_write`. Do not set `allow_unauthorized_writes`.
- Copy core migration `20261114090000_add_root_recording_id_to_recording_studio_events` when events have no `root_recording_id`.
- Point admin access at `access_recording_resolver`.
- Trashable 0.17 has no `kept_sql`. Kept reads stay on `Recording.kept` and `RecordingStudio.kept_sql`.
- Staff still reach a ticket message group only through an inherited grant. They are not seated on the group. The ticket creator still gets `:edit` on that one group.

## [0.35.3] - 2026-11-15

Allow recording_studio < 8.0 (core 7 phase 1).

### Changed
- Gemspec allows `recording_studio` `>= 6.14.0, < 8.0`. Development and the dummy stay on tag `v6.14.0`.

### Upgrade notes
- Bump to `0.35.3`. A host may resolve Recording Studio 7. This release does not change the tested pin.

## [0.35.2] - 2026-11-14

A customer message on a resolved ticket still reopens it. Support listens on Recording Studio `after_record` instead of prepending Messages `send_message`.

### Changed
- `Messages::ReopenOnCustomerMessage` registers once on `RecordingStudio.configuration.hooks.after_record` when the gem loads. It is not registered from `to_prepare`.
- The handler runs only for a created `RecordingStudioMessages::Message`. The group is `event.recording.parent_recording`. The actor is `event.actor`. Reopen still goes through `Tickets::ReopenFromCustomerMessage`.
- Removed `Messages::SendMessageReopen`.

### Upgrade notes
- Bump to `0.35.2`.
- No migration. Hosts do not call `SendMessageReopen.install!`.
- Reopen now runs inside the message transaction. A failed reopen rolls the message back with it.

## [0.35.1] - 2026-11-14

Search engine Instant uses Search's own hits, including the actor and root Search passes, then drops draft support pages. Other models in that result stay.

### Changed
- Engine Instant calls Search `InstantSearchesController#show`, then `InstantPages.live_only`. Draft `SupportPage` rows drop. Other allowlisted models stay.

### Upgrade notes
- Bump to `0.35.1`.
- No migration. A host on Search that requires a root for Instant hits gets those hits again. Draft support pages stay out of the engine Instant results.

## [0.35.0] - 2026-11-14

Kept recording reads use Recording Studio `Recording.kept` and `RecordingStudio.kept_sql`. Support no longer calls Trashable's query helpers or writes its own `trashed_at` filter.

### Changed
- Page, section, center, ticket, admin, and API lookups call `RecordingStudio::Recording.kept`.
- Section slug uniqueness and the current-ticket join use `RecordingStudio.kept_sql`.
- Gemspec requires `recording_studio` `~> 6.0, >= 6.14.0`. Development and the dummy pin tag `v6.14.0`.
- Dummy copies Recording Studio's `root_recording_id` migration for events.
- Gemspec floors are Accessible `>= 0.42.0, < 1.0` and Trashable `>= 0.16.0, < 1.0`. Development and the dummy pin tags `v0.42.0` and `v0.16.0`.
- Trashable `v0.16.0` registers the `:trashable` recording filter. `Recording.kept` hides trashed rows. The suite does not register that filter itself.
- Dummy resolves `omniauth` `2.4.1` (`CVE-2026-63183`). Users `v0.28.1` allows `~> 2.1`.

### Upgrade notes
- Bump to `0.35.0`. Require Recording Studio `>= 6.14.0` (tag `v6.14.0`), Accessible `>= 0.42.0` (tag `v0.42.0`), and Trashable `>= 0.16.0` (tag `v0.16.0`).
- Copy core migration `20261114090000_add_root_recording_id_to_recording_studio_events` if events do not yet store `root_recording_id`.
- Trashable `0.16` removes `recording_studio_trashable_kept_sql`, `recording_studio_trashable_active`, `recording_studio_trashable_including_trashed`, and `recording_studio_trashable_trashed_sql`. Accessible `0.42` no longer calls them. Set `config.access_management_actor_scope` (required since Accessible `0.36`) before manage access.
- Recording Studio API `v0.23.1` still calls `recording_studio_trashable_kept_sql`. The dummy bridges that call to `RecordingStudio.kept_sql`. Support's own code does not.
- Trash and restore still use `recording_studio_trashable_trash!` / `recording_studio_trashable_restore!`. No Support migration.

## [0.34.1] - 2026-11-13

A customer reply on an inherited ticket notifies the support team. Messages 0.26 sends that notice to everyone with effective `:view`, including access inherited from SupportCenter or AdminRoot, and never to the sender.

### Changed
- Gemspec floors are `recording_studio_messages` `>= 0.26.0, < 1.0` and `recording_studio_accessible` `>= 0.33.0, < 1.0`.
- Development and the dummy pin Messages `v0.26.0` and Accessible `v0.33.0`.

### Upgrade notes
- Bump to `0.34.1`.
- Pin Messages `v0.26.0` (`>= 0.26.0, < 1.0`) and Accessible `v0.33.0` (`>= 0.33.0, < 1.0`). Messages 0.26 calls `actors_with_access`, which is not in Accessible 0.32.
- No Support migration. Accessible 0.33 has no migration.
- A customer message notifies people who only inherit `:view`. They still have no grant on the message group. The sender is not notified.

## [0.34.0] - 2026-11-13

Ticket conversations use Messages inherited access. The customer who opens a ticket gets `:edit` on that message group. Staff reach it through access inherited from SupportCenter or AdminRoot. Support no longer seats staff on the group, and it no longer patches Accessible so a customer can grant themselves `:admin`.

### Changed
- SupportCenter enables messages with `access: :inherited` alongside `keys: [:support]` and `membership_locked: [:support]`. `create_group` seats nobody.
- `Tickets.open!` grants the customer `:edit` inside `allow_membership_change`. The recorded granter is an admin already held on an ancestor. That admin is not added to the group. A support-team opener gets no direct grant.
- Removed `OpenAccessManagement` and `sync_support_team_grants!`. Ticket show uses Accessible `:view` on the group. `Tickets.for_actor` keeps a support-team person's own list to tickets they created.
- Messages dependency floor is `>= 0.22.0`, which is the release that added `access: :inherited`.

### Upgrade notes
- Bump to `0.34.0`. Pin Messages `>= 0.22.0` (dummy stays on `v0.25.1`).
- Do not grant staff on ticket message groups. Inherited `:edit` on SupportCenter or AdminRoot is how they view and reply.
- A customer's only grant on the group is `:edit`. The granter named on that grant is an inherited admin and is not a member of the group.
- My tickets for a support-team actor lists tickets that actor created. Opening a ticket URL still allows anyone with `:view` on the group.
- Opening a ticket does not notify staff. Messages notifies direct grants, and the only new grant is the customer, who is the sender. Staff notifications need the Messages change for inherited recipients.
- No data migration. Dummy seeds no longer grant the sample admin on sample ticket groups.

## [0.33.2] - 2026-11-13

Search 0.10 Instant hits are empty without an actor. Section Instant still finds articles inside the section. Help and support desks keep a working unread toggle. Dummy writes stay open, and the Gemfile pins the current release tags.

### Changed
- Section Instant searches `SupportPage` inside the section audience. It does not call Search Instant `hits_for`, which returns nothing when the visitor has no Accessible grant.
- The Search engine Instant path passes the controller actor, then keeps live `SupportPage` rows.
- Help and support message desks build the unread-filter link on their own list path. Messages 0.25 `url_for` cannot reverse those host routes.
- Dummy sets `config.allow_unauthorized_writes` so seeds and tests can record before Accessible grants exist. Root switch tests grant `:view`. Users auth renders inside `recording_studio/default_layout`.

### Upgrade notes
- Bump to `0.33.2`.
- Pin Search `v0.10.0` or newer. Public `/help` Instant does not need an actor. The engine Instant path does: a signed-out request returns no hits.
- Messages `v0.25.1` unread toggle on a host desk needs this release. Older Messages builds did not render that button on the help thread.
- Recording Studio `v6.7.0` refuses writes unless the host sets `authorize_write` or `allow_unauthorized_writes`. Dummy uses the open-write flag. A production host should set `authorize_write`.
- Trashable `v0.14.0` needs `purge_at` on recordings. Root Switchable `v0.15.0` requires Accessible `:view` on the switch page when a current root is selected.
- Users `v0.28.1` calls `after_sign_in_path_for` with `public_send` while the method is private. Dummy publishes that method. Do the same if password sign-in raises `NoMethodError`.

## [0.33.1] - 2026-11-13

Sibling dependency ranges let later 0.x minors resolve. Notifications Email still accepts the held `0.3.1` and also `0.5.x`. Views stays compatible with the dummy `0.8.0` tag and later `0.x`. Moveable stays on the 3.2 API this gem calls and also allows host 4.x.

### Changed
- `flat_pack` and 0.x `recording_studio_*` dependencies use `>=` the previous floor and `< 1.0`, including `recording_studio_notifications_email` `>= 0.3.1, < 1.0` and `recording_studio_views` `>= 0.8.0, < 1.0`.
- `recording_studio_admin` is `>= 2.0, < 3.0`.
- `recording_studio_moveable` is `>= 3.2, < 5.0`. Support calls `Moveable.to` and `move_to!`, which 3.2 already provides.
- `recording_studio` is `~> 6.0, >= 6.1.0`.

### Upgrade notes
- Bump to `0.33.1`. Hosts on Notifications Email `0.3.1` stay compatible. Hosts on Moveable 4.x can resolve. Dummy GitHub tags are unchanged.

## [0.33.0] - 2026-11-12

Support tickets join the existing JSON API. Section list honors `?q=`.

### Added
- Public `support_tickets` `index` / `show` / `create` (`Tickets.open!`). Create uses the Accessible actor on the access grant. Callers see their own tickets; someone else's ticket is not found. Public show is `Tickets.for_actor` only. Support-team people read other tickets on operations show, not the public client.
- Operations `support_tickets` `index` / `show` / `update`. Index is `Tickets.current`. Update is `Tickets.update!` for `status` and `priority`. Same support-team gate as the HTML ticket controllers: Accessible `:edit` on SupportCenter via `access_grant.authorize!`.
- Ticket create reuses `Create`'s idempotency helpers. The HTML customer open form still sets priority, so public writable attributes keep `subject`, `body`, and `priority`.

### Fixed
- Operations `GET support_sections?q=` passes `q` to `Sections.public_index(query:)`.

### Upgrade notes
- Bump to `0.33.0`.
- Public tokens can open and read the grant actor's tickets. Operations support-team editors (`:edit` on SupportCenter) can list every current ticket and change status or priority.
- Status is `open` or `resolved`. Priority is `low`, `normal`, or `high`.
- Help-center page and section routes are unchanged except section list search.

## [0.32.2] - 2026-11-11

Page create with a non-section parent returns the same invalid `parent_id` error as section create. Section, page, and SupportCenter writes pass `actor:` into `record` / `revise`.

### Fixed
- `SupportPage` create looks up `parent_id` as a kept recording via `Lookup.kept_recording!`, not `Lookup.section!`. A present AdminRoot (or other non-section) parent raises `InvalidActionInputError` with a `parent_id` detail, same helper as section create when the center is missing or Recording Studio rejects the parent (`InvalidParent`).
- `Sections.create!` / `Pages.create!` / `revise!` and `SupportCenters.create!` pass `actor:` into `record` and `revise`, so core `ActorRequired` does not leak as an MCP internal error when `Current.actor` is unset.

### Upgrade notes
- Bump to `0.32.2`. No host code change.

## [0.32.1] - 2026-11-11

Support pages, sections, and centers sit in the Support group in API and MCP docs.

### Changed
- Type registrations pass `openapi: { tags: ["Support"], tag: { group: "Support" } }`. Scalar nests those resources in the Support tag group. MCP docs (`v0.30.3+`) put the types under the Support tag instead of leaving them ungrouped.

### Upgrade notes
- Bump to `0.32.1`. Docs grouping only; no host code change.

## [0.32.0] - 2026-11-11

Staff MCP can list, show, and create a SupportCenter on the operations API.

### Added
- `SupportCenter` on `:operations` (`index`, `show`, `create`) under AdminRoot. Public API still refuses it.
- `SupportCenters.create!` and `SupportCenters.kept`.

### Changed
- Section create with no SupportCenter, or a parent Recording Studio rejects, returns `InvalidActionInputError` with a `parent_id` detail instead of an MCP internal error.

### Upgrade notes
- Bump to `0.32.0`.
- Staff MCP can `list` / `describe` / `create` `SupportCenter` on `:operations`. Create still needs `parent_id` of the configured parent root (`AdminRoot` in dummy). Public tokens cannot.

## [0.31.0] - 2026-11-10

Support-team names say support inbox or support ticket. No aliases.

### Changed
- `StaffMessagesController` is `SupportInboxController`. Views live under `support_inbox/`.
- `StaffTicketsController` is `SupportTicketsController`.
- `RecordingStudioSupport.staff_permission` is `support_team_permission`.
- `Messages.staff_actor?`, `staff_actors`, `sync_staff_grants!`, and the rest of that family are `support_team_*`.
- API `can_view_as_staff?` / `authorize_staff_view!` are `can_view_as_support_team?` / `authorize_support_team_view!`.
- Instant search `audience: :staff` is `:support_team`. `Queries.staff_messages_path` is `support_inbox_path`.
- Route helpers such as `staff_ticket_update_path_for` are `support_ticket_update_path_for`.
- Product copy and docs use support inbox and support team. They do not use desk.

### Upgrade notes
- Bump to `0.31.0`.
- Point host routes at `support_inbox` and `support_tickets` if they named the old controllers.
- Call `support_team_permission` from Trashable and Moveable host hooks.
- Replace `staff_*` Messages helpers, API methods, Instant `audience: :staff`, and `staff_ticket_update_path_for`.
- There are no redirects or aliases.

## [0.30.0] - 2026-11-10

Tickets have no person field. Status is open or resolved, in the Messages thread header.

### Added
- A customer message on a resolved ticket reopens it through `Tickets.update!` (usual `updated` event). Staff replies do not.

### Changed
- Staff Status in the Messages header is a default Flatpack Button dropdown sized to the label (`messages_panel_right_header` and `messages_panel_right_header_mobile`). The trigger shows the current status. The menu PATCHes `/admin/support/tickets/:id` with Turbo Stream, same staff gate as before.
- Ticket status is `open` or `resolved`. `resolved_at` still stamps on resolve and clears on reopen.

### Removed
- Ticket assignee (`assignee_type` / `assignee_id`, the assignee index, `Tickets.update!` assignee, the header picker, Admin Unassigned widget and filter, and `support_tickets.unassigned_open`)
- `waiting_on_customer` and `waiting_on_support`

### Upgrade notes
- Bump to `0.30.0`.
- `bin/rails generate recording_studio_support:migrations`, then `bin/rails db:migrate`. Replace a copied ticket `create_table` that still has assignee columns. There is no backfill.

## [0.29.0] - 2026-11-10

Staff change ticket status and assignee on the open thread, not on a form above the inbox.

### Added
- Staff ticket Status and Assignee in the Messages conversation header (`messages_panel_right_header` and `messages_panel_right_header_mobile`). Compact unlabeled selects, save on change. Desktop widths fit the full status and assignee values. Shown only on the `:support` mount, only for groups tagged `support_ticket`, and only for actors with Accessible staff access on the SupportCenter. Customers and other groups get nothing. Turbo Stream keeps the thread open.

### Changed
- Dummy Messages pin is `v0.17.0`. Gemspec floor is `recording_studio_messages >= 0.17.0`.
- Open tickets screen subtitle is "Oldest first. Still waiting."
- Seeded staff reply on the invoice ticket is "It is there now…" so the apostrophe is not double-escaped in chat.

### Removed
- The Status and Assignee form above the staff inbox.
- Leftover "desk" names: `MessagesDeskHelper`, `desk_group_id`, `desk_path`, `user_desk_return_to`, `help_message_path_for_desk`, `DeskAccessNavigation`, `SupportMessagesDeskTest`, and `MessagesDeskTest`.

### Upgrade notes
- Bump to `0.29.0`. Pin Messages `>= 0.17.0` (dummy `v0.17.0`).
- Run `bin/rails generate recording_studio_messages:migrations` and `bin/rails db:migrate` if the host does not already have `recording_studio_message_reads` (Messages 0.15).
- Override nothing for the header. Support prepends the hooks onto Messages `PanelHelper`. Hosts that already defined those helpers should call `super` or drop their copy.

## [0.28.0] - 2026-11-09

**BREAKING.** Tickets are no longer children of a MessageGroup. Help sections are no longer children of Workspace. There is no data migration.

### Added
- `SupportCenter` recordable. Hosts record it under `config.parent_root_type` (default `AdminRoot`) during setup. Look up with `RecordingStudioSupport::SupportCenters.for_parent`, `current`, and `current!`.
- Messages mount `:support` (membership locked) lives on SupportCenter.
- Ticket threads link with Messages tag key `support_ticket`.
- Public `/help` and `/help/:uuid/:slug` stay published-only. Visitors do not need admin-root access.

### Changed
- `SupportSection` and `SupportTicket` parents are `SupportCenter`.
- `Tickets.open!` records the ticket under SupportCenter, then creates the tagged group, grants the requester, syncs staff via Accessible, and posts the first message.
- Staff access is Accessible `:edit` on the SupportCenter (or its admin-root parent). Dummy Messages pin is `v0.14.0`. Accessible pin is `v0.24.1`. Publishable dummy pin is `v0.13.2` (Flatpack `0.1.331+` dropdown). Flatpack pin is `0.1.341` (gemspec floor `>= 0.1.331`). Development and dummy pin Minitest `~> 5.26` so `Object#stub` stays available.
- Ticket `create_table` is a clean table with no `message_group_id`.

### Removed
- Ticket parentage under MessageGroup, and the 0.27 `drop_message_group` migration from the generator story.
- `User.admin`, `messages_admin_email`, `messages_admin_finder`, and staff shortcuts that used them.
- Messages enablement on dummy Workspace.

### Upgrade notes
- Bump to `0.28.0`. Pin Messages `>= 0.12.0` (dummy `v0.14.0`) and Accessible `~> 0.24`.
- Set `config.parent_root_type` before models load if it is not `AdminRoot`.
- Add `"RecordingStudioSupport::SupportCenter"` to `config.recordable_types`.
- Record a SupportCenter under that parent root. Do not expect the Admin section to create it.
- Move `Messages.to(keys: [:support], membership_locked: [:support])` off Workspace. SupportCenter already includes it.
- `bin/rails generate recording_studio_support:migrations`, then `bin/rails db:migrate`. Replace a copied ticket `create_table` that still has `message_group_id`. There is no backfill.
- Read a ticket thread with `Tickets.group_recording_for(ticket)` (tag lookup).
- Grant staff `:edit` on the SupportCenter or its admin root. Grant customers only on their MessageGroup.

## [0.27.1] - 2026-11-05

### Security
- Development and dummy lockfiles: Rails `8.1.4.1`, rack `3.2.8`, nokogiri `1.19.7`, loofah `2.25.3`, rails-html-sanitizer `1.7.2`. Dummy `net-ssh` stays `7.3.8`. No gemspec floor or cap changes.

## [0.27.0] - 2026-10-27

**BREAKING.** `SupportTicket` is a Recording Studio recordable. The `message_group_id` column is gone. Existing ticket rows are deleted. There is no backfill.

### Changed
- WAVE 1 cleanup (no product behavior change): untrack `coverage/` and `test/dummy/coverage/`; drop the dummy nested CI workflow, unused `test/dummy/install_page.html`, and the gem-rename suite; strip template `api_key` / `enable_feature_x` / `timeout` config; share `AssignActor` between Pages and Sections; align README install pins with gemspec floors plus dummy-tested tags; bump root lockfile `crass` to `1.0.8`.
- `RecordingStudioSupport::SupportTicket` declares `recording_studio_recordable` with label "Support ticket", `root: false`, and `allowed_parent_types: ["RecordingStudioMessages::MessageGroup"]`.
- `Tickets.open!` creates the ticket with `RecordingStudio.record!` (`action: "created"`) under the new MessageGroup. The conversation is that parent recording. One live ticket per thread is an app-level row lock. There is no unique index. A second live ticket raises `Tickets::AlreadyExists`. That sentence is the engine English key `recording_studio.support.messages.already_open`, and a missing key falls back to the English sentence. Dummy `fr.yml` mirrors engine keys for the locales test. This gem does not ship a French catalog.
- `Tickets.update!` revises the recording (`action: "updated"`) and stores the diff on the event as `metadata["changes"]`.
- Ticket metrics and the open-ticket and time-to-close screens count the current snapshot once. `oldest_open_age` and `avg_time_to_resolve` use the recording's `created_at`.
- Hosts register `"RecordingStudioSupport::SupportTicket"` in `config.recordable_types`.

### Removed
- `message_group_id`, unique index `index_rs_support_tickets_on_message_group_id`, and `SupportTicket#message_group_recording`.
- Presence and uniqueness validations on `message_group_id`.
- Template leftovers: `docs/gem_template/`, `enable_feature_x`, `timeout`, `api_key`, and `RECORDING_STUDIO_SUPPORT_API_KEY` on Support configuration. Support is not a keyed external API.

### Upgrade notes
- Bump to `0.27.0`.
- `bin/rails generate recording_studio_support:migrations`, then `bin/rails db:migrate`. The new migration deletes every row in `recording_studio_support_tickets`, then drops `message_group_id` and its unique index. Empty tables are safe. Do not expect old tickets to remain.
- Add `"RecordingStudioSupport::SupportTicket"` to `config.recordable_types` and run `RecordingStudio.validate_recordable_declarations!`.
- Read the ticket's conversation with `Tickets.group_recording_for(ticket)` (the parent recording). Do not query `message_group_id`.
- Drop `config.api_key`, `config.timeout`, `config.enable_feature_x`, and `RECORDING_STUDIO_SUPPORT_API_KEY` if a host still sets them. They were unused template leftovers.

## [0.26.0] - 2026-10-27

Support screens use Recording Studio 6.1's default layout and the 3-tier layout setting.

### Changed
- Runtime dependency `recording_studio` is `>= 6.1.0` (dummy tag `v6.1.0`).
- Runtime dependency `flat_pack` is `>= 0.1.315` (dummy commit `1fcbafe94f8eb118f0a22182f63f5110fcc97a56`, Flatpack `0.1.319`).
- Runtime dependency `view_component` is `>= 4.14, < 5` (dummy lock `4.19.0`).
- Messages dummy pin is `v0.9.0`. Publishable dummy pin is `v0.12.0`.
- Orderable pin is `v0.4.0`. Moveable pin is `v3.4.3`. Trashable pin is `v0.12.0`. Those releases stop including `RecordingStudio::UsesDefaultLayout`.
- Accessible pin stays `v0.19.1`. Attachable pin stays `v0.15.0`. Notifications pin stays `v0.7.0`. Admin dummy pin is `v2.7.0`. Root Switchable dummy pin is `v0.10.0`.
- `RecordingStudioSupport::Configuration#layout` defaults to `nil` and accepts only values `RecordingStudio::Layout.accept` allows.
- Support controllers call `recording_studio_layout { RecordingStudioSupport.configuration.layout }`.
- Page titles are `content_for :title` and `content_for :subtitle`. The default layout draws the only `h1`.
- Back and close use `flat_pack_page_nav(round: true, style: :default, ...)`.
- Page actions use `register_page_nav`. The staff page trash control and publish actions stay in `recording_studio_page_nav_right`.
- Cards use `background:`, `border:`, and `shadow:` instead of `style:` and `theme:`.

### Removed
- `RecordingStudio::UsesDefaultLayout` and hard-coded `layout "recording_studio/default_layout"` on Support and dummy controllers.
- `recording_studio_page_nav`, `:page_nav_back_*`, `:page_nav_anchor_*`, and `:page_nav_secondary_anchor_*`.
- `RecordingStudioSupport::PageNavCompat`.

### Upgrade notes
- Bump to `0.26.0`. No Support migration.
- Pin Recording Studio `v6.1.0`, Flatpack `0.1.319` (commit `1fcbafe94f8eb118f0a22182f63f5110fcc97a56`), and ViewComponent `4.19.0`.
- Pin Messages `v0.9.0`, Publishable `v0.12.0`, Orderable `v0.4.0`, Moveable `v3.4.3`, Trashable `v0.12.0`, Accessible `v0.19.1`, Attachable `v0.15.0`, Notifications `v0.7.0`, Admin `v2.7.0`, and Root Switchable `v0.10.0`. Accessible `0.20` and later reject the first-owner grant Messages still uses. Attachable `0.22` and Notifications `0.13` need schema this release does not ship.
- If a sibling gem still requires `recording_studio` below 5, load the same widen hook this repo uses, or move that gem to a release that allows `6.1.0`.
- Set `config.layout` only when this gem should not follow the host layout. Leave it `nil` to use `RecordingStudio.configuration.layout`, then `recording_studio/default_layout`.
- Replace host layout forks that still read `:page_nav_*` slots. Render `flat_pack_page_nav_tag`, `page_nav_button_group`, and `content_for(:page_nav_right)`. Load Flatpack stylesheets before Tailwind.
- Drafts stay off public `/help`. Staff access stays `RecordingStudioSupport.staff_permission` on the admin root. Do not fork `recording_studio_messages/message_groups/desk`.

## [0.25.1] - 2026-10-22

`recording_studio_metrics` `>= 0.5.0, < 1.0` (CI tested with 0.5.0). No code change.

### Changed
- Runtime dependency `recording_studio_metrics` is `>= 0.5.0, < 1.0` (CI tested with 0.5.0).

### Upgrade notes
- Bump to `0.25.1`. No migration. No code change.

## [0.25.0] - 2026-10-21

Help page views use RecordingStudio_views instead of Support’s own counter.

### Added
- Runtime dependency `recording_studio_views` `>= 0.8.0, < 0.9` (dummy GitHub tag `v0.8.0`). Dummy also pins Logs `v0.5.0`.
- `SupportPage` enables `:viewable`. Hosts mount Views, add `recording_studio_track_views` plus the collector, implement public `current_recording`, and set Accessible `tracking_access_action` so public help still counts.
- `bin/rails recording_studio_support:backfill_page_views` copies `recording_studio_support_page_views` into Views raw logs once, keeping recording, actor, and timestamp.

### Changed
- Staff preview and public article show no longer write `RecordingStudioSupport::PageView` rows.
- Admin Help page views and `support_page_views.over_time` read Views raw logs scoped to Support pages. Public metric key, unit, and series shape stay the same (`created_at`, no `group_by`).

### Deprecated
- `RecordingStudioSupport::PageView` and `recording_studio_support_page_views`. Do not drop the table in this release.

### Upgrade notes
- Bump to `0.25.0`. Pin Views `>= 0.8.0, < 0.9` (tag `v0.8.0`) and Logs `>= 0.4.0, < 0.6` (tag `v0.5.0`).
- Generate Views and Logs migrations, mount `/recording_studio_views`, add the layout helper and collector, implement public `current_recording` (Publishable public pages set `@parent_recording`), configure `tracking_access_action`, run the backfill, and schedule Logs jobs. Optional MaxMind geo is in the Views docs.

## [0.24.0] - 2026-10-20

Admin Support Help page views hides x labels. Time to close and Help page views
screens filter by date range and group by.

### Added
- `/admin/screens/help_page_views` and `/admin/screens/time_to_close` use Admin
  `filter :date_range`, `filter :group_by`, and `filter_presentation :inline`.
  Date range bounds the table. Group by buckets the chart by day, week, or month.

### Changed
- Help page views widget on `/admin/sections/support` sets Admin `chart_options`
  `xaxis.labels.show: false`.

### Upgrade notes
- Bump to `0.24.0`. No migration. No Admin pin change (`~> 2.0`, dummy tag `v2.3.0`).

## [0.23.2] - 2026-10-20

Admin Support hub links stay secondary, Time to close hides x labels, Help page views plot.

### Changed
- Support pages on `/admin/sections/support` uses the same secondary button as the other hub links.
- Time to close widget sets Admin `chart_options` `xaxis.labels.show: false`.
- Help page views widget and screen map Metrics `{ date:, value: }` (and Date x values) to Apex `{ x:, y: }` strings.

### Upgrade notes
- Bump to `0.23.2`. No migration.

## [0.23.1] - 2026-10-20

Help page views charts use Metrics `0.5` `{ x:, y: }` points.

### Changed
- Runtime dependency `recording_studio_metrics` is `>= 0.5.0, < 0.6` (GitHub tag `v0.5.0`).
- Admin Help page views widgets and screens pass through that series shape.

### Upgrade notes
- Bump to `0.23.1`. No migration.
- Pin `recording_studio_metrics` `>= 0.5.0, < 0.6` (tag `v0.5.0`). Charts that still
  send `[date, value]` pairs plot at x=0.

## [0.23.0] - 2026-10-19

Admin Support hub shows queue and help-view metrics from RecordingStudioMetrics.

### Added
- Admin widgets for `support_tickets.unassigned_open`, `support_tickets.oldest_open_age`,
  `support_tickets.avg_time_to_resolve`, and `support_page_views.over_time`.
- Unassigned tickets opens Open tickets filtered to Unassigned (`status: open`,
  no assignee). Oldest open ticket opens that table oldest first.
- Time to close and Help page views each have an Admin screen (chart plus table).
- Time to close series emit `{ x:, y: }` objects (ApexCharts 3.45.1 plots
  `[date, value]` pairs at x=0). Minutes, hours, or days, without trailing zeros.

### Upgrade notes
- Bump to `0.23.0`. No migration.
- No new gems. Widgets use the existing `recording_studio_metrics` and
  `recording_studio_admin` pins.

## [0.22.0] - 2026-10-16

Admin Support pages declare the same writes the Admin API already performs.

### Fixed
- Operations `SupportPage` registration keeps `create` / `update` / `destroy`
  (plus `index` / `show`) so MCP `describe` matches the handlers. Public
  pages stay `index` / `show`. The v0.12.0 split is unchanged: public reads,
  Admin writes.
- Support list handlers read `PaginateResourceCollection` `Page` rows and
  meta. API 0.8+ returns that object instead of a Hash. A Hash payload still
  works. The paging implementation stays in the API gem.

### Upgrade notes
- Bump to `0.22.0`. No migration.
- Hosts on `recording_studio_api` `0.8` or newer can list Support pages and
  sections without `undefined method fetch` on `Page`. Dummy still pins
  API `v0.7.0`.

## [0.21.0] - 2026-10-14

### Added
- `support_page_views.over_time`: Support page views (`PageView` rows) by `created_at`. No migration.

### Changed
- Runtime dependency `recording_studio_metrics` is `>= 0.3.0, < 0.4` (same 0.3 line as `~> 0.3`).

### Upgrade notes
- Bump to `0.21.0`. No migration.
- Pin `recording_studio_metrics` `>= 0.3.0, < 0.4`. The host still calls
  `RecordingStudioMetrics::Api.register!(api: :operations)`. This gem only
  registers definitions and authorizes them with `can_view_metrics?`.

## [0.20.0] - 2026-10-14

### Added
- `support_tickets.avg_time_to_resolve` (timeseries, unit `seconds`): mean seconds from `created_at` to `resolved_at` for resolved tickets, bucketed by `resolved_at`. Takes `from` / `to` / `interval` and `group_by=priority` (groups under `min_group_size` 5 fold into `other`). No filters (Support has no ticket list endpoint). Same site scope, `:operations` exposure and staff metrics check as the other ticket metrics. No migration.

## [0.19.0] - 2026-10-14

Route help-section list search through Recording Studio Search instead of hand-rolled `ILIKE`.

### Changed
- `SupportSection` includes `RecordingStudioSearch::Searchable` (`pg_trgm` against
  `title` / `slug`).
- `Sections.apply_query` uses `SupportSection.search` (same shape as
  `Pages.apply_query` / `SupportPage.search`). The join + `ILIKE` path is gone.
- Migration adds generated `search_vector` plus trigram indexes on
  `recording_studio_support_sections`.

### Upgrade notes
- Bump to `0.19.0`.
- Run `bin/rails generate recording_studio_support:migrations` and
  `bin/rails db:migrate` for `search_vector` on support sections.
- Search still depends on `recording_studio_search` `~> 0.6` (tag `v0.6.0`).
- Matching is trigram / full-text (case-insensitive, partial/token), not SQL
  `ILIKE '%term%'`. Representative blank, partial, mixed-case, and no-match
  queries stay covered by domain tests.

## [0.18.0] - 2026-10-14

Support queue metrics on the operations API.

### Added
- `support_tickets.unassigned_open` (count): open tickets (`status: "open"`,
  same scope as `support_tickets.open`) with no assignee (`assignee_id` is nil).
- `support_tickets.oldest_open_age` (scalar, unit `seconds`): seconds since the
  `created_at` of the oldest open ticket. With no open tickets the value is empty, so the
  JSON response omits `value`.
- Both are site-wide, exposed to `:operations`, and use the same AdminRoot
  `:view` check (`Api::Access.can_view_metrics?`) as the existing Support metrics.
- `group_by` on Support ticket metrics (Recording Studio Metrics 0.3):
  `support_tickets.open` and `support_tickets.unassigned_open` group by `priority`;
  `support_tickets.opened` groups by `status` or `priority` and takes `from`/`to`/`interval`.
  Groups under the default `min_group_size` (5) fold into `other`, so groups plus
  `other` equal the total. `oldest_open_age` (custom) and the `by_status`/`by_priority`
  breakdowns cannot take `group_by` in Metrics 0.3. No assignee grouping.
- Catalog entries now carry Metrics 0.3 `group_by`, `min_group_size`, `date_range`,
  `timezone` and `freshness` (cache-derived, 5 minutes by default).

### Changed
- Runtime dependency `recording_studio_metrics` `~> 0.3` (GitHub tag `v0.3.1`, gem 0.3.0).

### Upgrade notes
- Bump to `0.18.0`. No migration.
- Pin `recording_studio_metrics` to tag `v0.3.1` (`~> 0.3`).

## [0.17.0] - 2026-10-13

Pin Trashable `v0.9.0` and route the section slug join through `kept_sql`.

### Changed
- `SupportSection` slug uniqueness join uses
  `recording_studio_trashable_kept_sql` instead of raw `trashed_at IS NULL`.
- Runtime dependency `recording_studio_trashable` `~> 0.9` (GitHub tag `v0.9.0`).

### Notes
- Kept page/section AR filters keep main’s additive `where(trashed_at: nil)`.
  Trashable’s `recording_studio_trashable_active` unscopes `trashed_at` first,
  which differs from main on hosts with a `default_scope { where(trashed_at: nil) }`
  (and on relations that already constrain `trashed_at`). Parity tests cover that.
- Support does not call `void_recording!` or the kept/trashed predicates;
  trash/restore still go through `recording_studio_trashable_trash!` / `restore!`.

### Upgrade notes
- Bump to `0.17.0`. No migration.
- Pin `recording_studio_trashable` to tag `v0.9.0` (`~> 0.9`).
- Section slug join SQL uses quoted identifiers from `kept_sql` (same predicate).

## [0.16.1] - 2026-10-09

Site-wide metrics deny when the admin-root resolver cannot run, instead of failing discovery.

### Fixed
- Metrics authorization uses `RecordingStudioSupport::Api::Access.can_view_metrics?`.
  That check resolves the admin root with `site_admin_recording_resolver`, then
  `access_recording_resolver`, and returns false if the chosen resolver raises.
  Staff view, create, move, and write still resolve through `access_recording_resolver`
  and still let resolver errors surface.

### Upgrade notes
- Bump to `0.16.1`. No migration.
- Operations metrics prefer the site admin recording when
  `site_admin_recording_resolver` is set. Staff create, move, and write
  authorization is unchanged.

## [0.16.0] - 2026-10-09

Site-wide Support metrics register with Recording Studio Metrics for the operations API.

### Added
- `RecordingStudioSupport::Metrics.register!` registers `:support_tickets` and
  `:support_pages` (`blast_radius: :site`) with RecordingStudioMetrics. Tickets:
  `support_tickets.open` (status open), `support_tickets.by_status`,
  `support_tickets.by_priority`, `support_tickets.opened` (`created_at`).
  Pages: `support_pages.total` counts live recordings via
  `Admin::Queries.kept_page_recordings` (the Admin Support pages card), not
  SupportPage snapshots. Each metric is exposed on `:operations` only.
  `api_authorize` uses `RecordingStudioSupport::Api::Access.can_view_as_staff?`
  (AdminRoot `:view`).
- Runtime dependency `recording_studio_metrics` `~> 0.2` (GitHub tag `v0.2.0`).

### Upgrade notes
- Bump to `0.16.0`. No migration.
- Add `recording_studio_metrics` at tag `v0.2.0`.
- This gem does not call `RecordingStudioMetrics::Api.register!`. The host
  registers Metrics endpoints once:

```ruby
RecordingStudioMetrics::Api.register!(api: :operations)
```

## [0.15.0] - 2026-10-08

### Changed
- **Breaking:** Public JSON keeps only page reads. `GET support_pages` and `GET support_pages/:id` (including list `?q=`) stay on `/recording_studio_api/api/v1`. Section list/show and nested section-page reads live on `:operations`. Writes, page `move`, and page `publish` / `unpublish` stay on operations.
- Support registers per-type handlers through `RecordingStudioApi.register_resource_handler`. Dummy pins Recording Studio API `v0.6.9`. Handlers load records themselves so an AdminRoot-bound operations client can reach Workspace help. Page `publish` / `unpublish` delegate to `RecordingStudioPublishable::Api::Perform`. The Intercept prepends are gone.
- **Removed:** API-only `SearchLimit` (per-client Support search rate limit). List `?q=` still uses `Pages.for_root` / `Pages.for_section`.
- Handlers call `Pages` / `Sections` `create!` / `revise!` / `trash!` and `Pages.move!` (`recording.move_to!`). Writes authorize AdminRoot `:edit` the same way staff `authorize_support!(:edit)` does. Move and trash then use Trashable and Moveable. Hosts that want AdminRoot-only operations clients to pass those mixins set `authorization_resolver` / `authorization_hook` to `RecordingStudioSupport.staff_permission(actor:, recording:)` (`nil` falls through). Dummy does. Support does not overwrite those configs at boot.
- API-only `SearchLimit`, skipped move `authorize_action!`, and global destination `Recording.find_by` are gone. List `?q=` uses `Pages.for_root`.

### Upgrade notes
- Pin `recording_studio_api` to `v0.6.9` or newer.
- Move `GET support_sections` and nested section-page reads to `/recording_studio_api/apis/operations/v1/…`.
- Keep `GET support_pages` on the public API. Do not rely on per-client Support search rate limits.
- Register the workspace as an operations access-point type (dummy does) so member lookup can see help records. Grant the same client AdminRoot `:view` / `:edit`. Support handlers authorize AdminRoot; they do not replace lookup.
- Pin Moveable `v3.2.0` (`~> 3.2`). Copy the dummy Trashable `authorization_resolver` and Moveable `authorization_hook` lines so staff move/trash can run through those gems.

## [0.14.0] - 2026-10-08

Support tickets. Each ticket owns a MessageGroup under the Workspace `:support` mount.

### Added
- `SupportTicket` model (`subject`, `status`, `priority`, nullable `assignee`, `resolved_at`) with a `message_group_id` uuid. That column was not a foreign key to the MessageGroup recording.
- `RecordingStudioSupport::Tickets.open!` — creates ticket + MessageGroup + staff grants + initial message in one transaction
- User desk ticket list / new / show at `/help/messages` (no more one-group-per-user bootstrap)
- Staff desk ticket status and assignee edits on the ticket only (`PATCH /admin/support/tickets/:id`)
- Workspace `:support` mount uses Messages `membership_locked: [:support]`; staff grants go through `RecordingStudioMessages.allow_membership_change`
- Ticket desk copy under `recording_studio.support.messages.*` (list, new ticket, statuses, priorities)

### Changed
- Support no longer uses Messages 1:1 helpers (`find_or_create_user_group`, `user_group_on_mount`, `create_user_group!`)
- Workspace Messages enablement uses `membership_locked: [:support]` (Messages `~> 0.5`)
- `OpenAccessManagement` composes under Messages `MembershipLock` so authorizer wraps do not recurse

### Upgrade notes
- Bump to **0.14.0** (minor: tickets). Run `bin/rails generate recording_studio_support:migrations` and `bin/rails db:migrate` for `recording_studio_support_tickets`
- Point host routes at user desk `index` / `new` / `create` / `show` (installer does this for new installs)
- Existing per-user MessageGroups are not migrated; new conversations open as tickets
- Messages stays on `~> 0.5` (dummy/development pin `v0.5.2`; membership lock ships in Messages 0.3.1+)
- Enable Messages with `membership_locked: [:support]` on Workspace so ticket conversations hide **+ Access** and refuse manage/grant without `allow_membership_change`
- Hosts that translate Support should copy the new `recording_studio.support.messages.*` ticket keys from `config/locales/en.yml` (dummy `fr.yml` is updated)

## [0.13.0] - 2026-10-08

Customer-facing Support copy now lives under `recording_studio.support.*` so hosts can translate public help, search chrome, contact CTAs, the signed-in `/help/messages` desk, and related screens.

### Added
- Engine ships English only in `config/locales/en.yml`
- Nested keys: `t("recording_studio.support.help.search_placeholder")` (not a top-level `recording_studio_support:` namespace)
- Dummy hosts English and French via Recording Studio Internationalization, with a compact language selector in the top nav

### Upgrade notes
- Bump to **0.13.0** (minor: hosts can translate customer Support screens). No migration
- English screens stay the same. Helper arguments and `RecordingStudioSupport.configure` copy that already accept custom text (`public_help_title`, `public_help_subtitle`, `public_contact_label`, `public_section_subtitle`, Search `placeholder:`) still win over the locale default. A host that keeps the English default string follows I18n
- To offer another language, copy `recording_studio.support.*` from `config/locales/en.yml` into the host (`config/locales/<locale>.yml`) and list that locale in `config.i18n.available_locales`. Dummy `test/dummy/config/locales/fr.yml` is a complete starting point
- Do not add `RecordingStudio_Internationalization` as a gem dependency of this engine. Use plain Rails I18n. Internationalization is a host (and dummy) concern
- Help article titles/bodies, category names, and other content written by staff or stored in the database are data. This gem does not translate them
- Staff `/admin/support` screens stay English
- Allows Notifications 0.4. Gemspec Notifications is `>= 0.3.1`, `< 1` (same style as notifications_email / notifications_push). Dummy and development pin Messages `v0.5.2` and Notifications `v0.4.0` so help-desk and notification chrome can follow the locale. Dummy Users is `v0.15.0`. Gemspec Messages stays `~> 0.5` (covers 0.5.x). Notifications Email stays `~> 0.3.1`. Dummy and development pin Flatpack `v0.1.206` so kit copy can follow the locale.

## [0.12.0] - 2026-10-08

### Changed
- **Breaking:** Support JSON writes leave the public API. `support_sections` and `support_pages` register `index`/`show` (and nested pages `index`/`show`, including `?q=`) on public. `create`/`update`/`destroy` and page `move` register on the host Admin API named `:operations` (`/recording_studio_api/apis/operations/v1/…`). Operations registrations pass `operations:` so the named-API `:read_only` default does not apply. Writes still require Accessible `:edit` on AdminRoot.
- Dummy pins `recording_studio_api` `v0.6.4` and names `:operations`. Drop the `Access.roles` shim (API 0.6.1+).

### Removed
- **Breaking:** `GET /recording_studio_api/api/v1/support/search` (`support_search`). Nested `GET support_sections/:id/pages?q=` and list `GET support_pages?q=` stay.

### Upgrade notes
- Pin `recording_studio_api` `v0.6.4` (or another 0.6.x that has named-API registration). Configure `config.api :operations` with `default_access = :read_only`. Provision write clients on the operations API (`api: :operations`); public tokens are rejected there.
- Move create/update/destroy and page move callers from `/recording_studio_api/api/v1/…` to `/recording_studio_api/apis/operations/v1/…`.
- Stop calling `GET support/search`. Use `GET support_pages?q=` or nested `GET support_sections/:id/pages?q=`.
- Delete any host `Access.roles` shim if you were on API `v0.5.5`.

## [0.11.0] - 2026-10-07

### Added
- General Support search at `GET /recording_studio_api/api/v1/support/search?q=` (`register_endpoint` name `support_search`). One `records` array of matching `SupportSection` and `SupportPage` records (default order: sections, then pages). Sections match title/slug via `Sections.apply_query` (`ILIKE`; no `search_vector`). Pages reuse `Pages.apply_query` / `SupportPage.search`. Same Access/scoping and per-client `SearchLimit` as list `?q=`. Empty `q` is a scoped live index of sections and pages and does not count against the bucket. List and nested `?q=` on `support_pages` are unchanged.

### Changed
- Dummy and development pins Accessible `v0.11.1`, Admin `v2.0.4`, Attachable `v0.7.1`, Messages `v0.4.3`, Moveable `v3.0.3`, Notifications `v0.3.4`, Notifications Email `v0.3.4`, Orderable `v0.2.5`, Publishable `v0.4.2`, Trashable `v0.4.4`. Dummy also pins Users `v0.12.5` and Root Switchable `v0.5.3`. Flatpack moves to tag `v0.1.198`. Recording Studio stays on `v4.2.2`. API stays on `v0.5.5`.
- Gemspec Accessible `~> 0.11`, Attachable `~> 0.7`, Messages `~> 0.4`, Publishable `~> 0.4`
- Dummy Accessible schema includes access invitations and stores roles as strings (`view`, `edit`, `admin`)
- Dummy API initializer exposes `RecordingStudio::Access.roles` from Accessible's ranked names so API `v0.5.5` can still authorize member actions

### Upgrade notes
- Pin the kit tags above. Run Accessible's 0.8–0.11 migrations (invitations table, `depends_on_recording_id` if missing, role integer → string). Attachable `v0.7.1` adds `root_recording_id` plus caption/credit/alt on attachments. Messages `v0.4.3` adds public contact intents. Users `v0.12.5` allows blank profile surname and time zone.
- Grant access through Accessible services (`bootstrap_owner_access!` / `grant_access`). Do not create `RecordingStudio::Access` rows. Roles are strings, not integers.
- Hosts still on API `v0.5.5` can shim `Access.roles` in the dummy/host initializer (API gem code is not yet Accessible 0.11-native).
- Pin Flatpack `v0.1.198` (Content + dense lists as `gap-1`).

## [0.10.0] - 2026-09-23

Signed-in Support ↔ Messages desk. One conversation per user under the Workspace `:support` mount.

### Added
- Dependency on `recording_studio_messages` `~> 0.3.0`, `recording_studio_notifications` `~> 0.3.1`, and `recording_studio_notifications_email` `~> 0.3.1`
- User desk at `GET /help/messages` (auth required) and staff desk at `GET /admin/support/messages` (auth + staff)
- First-open create/bootstrap of one MessageGroup per signed-in user; staff `:edit` grants sync on open
- Staff set via `messages_admin_email` (or `messages_admin_finder` / `User.where(admin: true)` when blank)
- `:message_received` notifications on in-app + email
- Default `public_contact_href` of `/help/messages`
- Contact Support Card on article + section browse (`mt-10` under the article Grid); section search no-results uses inline Flatpack Link copy (`Try another keyword or {contact}.`) instead of an EmptyState Button slot
- Contact links inside the section Instant frame target Turbo frame `_top` so `/help/messages` loads as a full page
- Desk "+ Access" targets Turbo frame `_top` so the access page is not loaded into the chat panel frame
- Thread-local open-access gate for first-open MessageGroup grants (no process-global Accessible authorizer hole)
- User and staff desk Flatpack PageTitle cues; sidebar sender names prefer `display_name`

### Changed
- Gemspec Accessible pin `~> 0.9.1`, Attachable pin `~> 0.5.1`
- README no longer claims “no inbox / no chat”

### Upgrade notes
- Pin Messages `v0.3.0`, Notifications `v0.3.1`, Notifications Email `v0.3.1`, Accessible `v0.9.1`, Attachable `v0.5.1`
- Enable `Messages.to(keys: [:support])` on Workspace; register MessageMount / MessageGroup / Message
- Mount Messages + Notifications engines; add `/help/messages`; run Messages, Notifications, and Accessible `depends_on_recording_id` migrations
- Add Tailwind `@source` lines for Messages views; set Notifications Email `config.from`
- Optional: set `config.messages_admin_email = "support@example.com"` to limit staff to one inbox person
- Contact footer now shows by default (`public_contact_href = "/help/messages"`). Set it to `nil` to hide

## [0.9.8] - 2026-09-17

Staff preview uses Publishable QuickActions. Publishable pin is `v0.3.1`.

### Changed
- Depend on `recording_studio_publishable` `~> 0.3` (dummy GitHub tag `v0.3.1`)
- Staff article preview replaces the Publish button and Live/Draft display with `RecordingStudioPublishable::QuickActions::Component` (Draft / scheduled date / Published, Publish now, Schedule, Unpublish, Preview or View, SEO, Social)
- Public article show renders `publishable_preview_badge` on Publishable Preview

### Upgrade notes
- Pin `recording_studio_publishable` to `v0.3.1` (`~> 0.3`)
- If you overrode staff `pages/show`, render QuickActions instead of a Publish link plus a Live/Draft button
- Preview is `/recordings/:id/publishable/preview`, not a query on the public URL

## [0.9.7] - 2026-09-17

### Added
- Optional Recording Studio API slice for `support_sections` and `support_pages` (host adds `recording_studio_api`; dummy mounts it)
- Installer/agent endpoint list in `docs/api.md` (auth, routes, fields, search, examples)
- Article search on `GET support_pages?q=` (and nested section `pages?q=`) through `SupportPage.search`. Default 30 searches per API client per minute (`429` when exceeded)
- Admin Support hub PageTitle (`admin_help_title`) already defaulted to **Support** instead of Help

### Changed
- Documented the Recording Studio API slice for sections and pages (`docs/api.md` endpoint list; `docs/api-plan.md` design)

### Upgrade notes
- New installs and hosts that omit `admin_help_title` get **Support** on `/admin`
- Hosts that still set `config.admin_help_title = "Help"` keep Help until they change the initializer
- JSON API is optional. Add `recording_studio_api` `v0.5.5`, install/migrate, mount, and enable `:api_access_point` on roots that hold keys. Writes still need AdminRoot `:edit`. `GET support_pages?q=` uses Recording Studio Search (not Instant). Tune `api_search_rate_limit_*` if 30/minute is wrong. Endpoint list: `docs/api.md`

## [0.9.6] - 2026-09-16

### Changed
- Dummy PageNav no longer shows Sign out or the Root Switchable workspace control
- Public `/help` home centers a larger title, uses a taller Search field, and lays section cards in a 3-column Grid
- Public article show uses a larger, centered title, shows the calendar day as the PageTitle subtitle (not `description`), and renders body images full-width in a `<figure>`
- Public article body wraps in `FlatPack::Content::Component` (18px reading type). Pin Flatpack to `adc3c6ed9ea6` (PR #215). No `v0.1.185` tag yet
- Dummy payment article uses a parked `public/how-to-update-payment.jpg` credit-card form (no web fetch at seed time)

### Upgrade notes
- Pin `flat_pack` to `adc3c6ed9ea6` (or a later tag that includes Content)
- If you overrode public `/help` index or article show, adopt the centered title, prominent Search, 3-column section cards, larger article title, date subtitle, figure-wrapped images, and `FlatPack::Content::Component` around the body (or keep your override intentionally)

## [0.9.5] - 2026-09-11

Help article (`SupportPage`) search uses Recording Studio Search trigram (`pg_trgm`), not `ILIKE`. Sections stay on `ILIKE`. No AI / pgvector. Public and staff section page search type into Search Instant UI (Turbo Frame); the query is still trigram.

### Added
- Dependency on `recording_studio_search` (`~> 0.4`); this repo vendors `vendor/recording_studio_search` at upstream `d9cc54dd33ec625dd618f5520de56b9b49a29e01` (Search PR #2 Instant UI) while that repo is private to CI
- Instant search on public `/help/sections/:slug` and staff section show (`instant_search_field` + frame `support_page_search_results`)
- Host Instant routes: `/help/sections/:slug/instant_search` and `/admin/support/sections/:id/instant_search`
- Dummy allowlists only `RecordingStudioSupport::SupportPage` and mounts `RecordingStudioSearch::Engine`
- `SupportPage` is searchable with `backend: :pg_trgm`, `against: { title: "A", body: "D" }`
- Migration adds generated `search_vector` plus trigram indexes on `recording_studio_support_pages`
- Dummy installs Search (`default_backend = :pg_trgm`) and the query-cache migration

### Changed
- `Pages::Lookups` page filters call `SupportPage.search` / relation search instead of title/body `ILIKE`
- Section search (`Sections` and `/help?q=`) is unchanged (`ILIKE` on section titles)
- Search Instant engine hits for `SupportPage` are limited to live (`indexable`) pages

### Upgrade notes
- Add `recording_studio_search` `~> 0.4` to the host Gemfile (GitHub pin until a tag exists; see README)
- Run `bin/rails generate recording_studio_search:install` and migrate (query-cache table; no vector extension)
- Run `bin/rails generate recording_studio_support:migrations` and `bin/rails db:migrate` for `search_vector` on support pages
- Set `config.default_backend = :pg_trgm` and `config.instant_search_models = ["RecordingStudioSupport::SupportPage"]` only
- Mount `RecordingStudioSearch::Engine`, pin Instant Stimulus, add `/help/sections/:slug/instant_search`
- Do not run `searchable_pgvector` for Support

## [0.9.4] - 2026-09-11

Dummy and host kit pins match current healthy Recording Studio org tags.

### Changed
- Recording Studio GitHub pin `v4.2.0` → `v4.2.1`
- Dummy Users pin `v0.9.0` → `v0.11.0`
- Dummy Root Switchable pin `v0.5.0` → `v0.5.1`
- Moveable `3.0.0` → `v3.0.1`, Orderable `0.2.0` → `v0.2.2`, Publishable `v0.2.0` → `v0.2.1`, Trashable `0.4.0` → `v0.4.1`
- Icons now pins the released tag `v0.1.1` instead of floating GitHub HEAD

### Upgrade notes
- Point host Gemfiles at the tags above. Gemspec `~>` constraints are unchanged.
- Dummy does not enable Devise `:confirmable`; Users 0.11.0 confirmations mapping is only needed if the host turns that on.

## [0.9.3] - 2026-09-10

Help pages (articles) get the same optional Heroicons `icon` as sections, defaulting from the parent section on staff new/edit.

### Added
- Optional `icon` string on `recording_studio_support_pages`
- Staff page new/edit Icon field with live Flatpack preview, tucked with Section under collapsed **Advanced settings** after Body (shared with sections via `recording-studio-support--icon-preview`)
- New pages prefill from the selected section’s icon; changing Section updates the field when it still matches the previous section default (or is blank)
- Edit prefills a blank page icon from the parent section (saving without clearing stores that default)
- Shared `HasHeroicon` concern for section and page normalization/validation
- Dummy seeds copy each section’s icon onto its seeded pages

### Changed
- Stimulus controller renamed from `section-icon-preview` to `icon-preview` (same importmap pin / eager load)

### Upgrade notes
- Run `bin/rails generate recording_studio_support:migrations` and `bin/rails db:migrate` for the page `icon` column
- Existing pages keep `icon` nil until edited or re-seeded; blank icons stay blank
- No new Stimulus pin is required if you already eager-load Support controllers from 0.9.2 — the controller file name changed; restart the app so importmap picks it up

## [0.9.2] - 2026-09-09

Help sections can show a Heroicons icon on the public `/help` list.

### Added
- Optional `icon` string on `recording_studio_support_sections` — paste a [Heroicons](https://heroicons.com/) short name (e.g. `credit-card`)
- Staff section new/edit form field for Icon, with a live Flatpack preview beside the field
- Public `/help` section cards render the icon to the left of the title and article count when set
- Dummy seeds set icons on Billing (`credit-card`), Developers (`code-bracket`), and Getting started (`rocket-launch`)
- Stimulus `recording-studio-support--section-icon-preview` (importmap + eager load in the host)

### Upgrade notes
- Run `bin/rails generate recording_studio_support:migrations` and `bin/rails db:migrate` for the `icon` column
- Existing sections keep `icon` nil until edited or re-seeded; blank icons skip the glyph on `/help`
- Pin Support controllers and eager-load them (dummy already does):

```ruby
# config/importmap.rb
pin_all_from RecordingStudioSupport::Engine.root.join("app/javascript/recording_studio_support/controllers"),
             under: "controllers/recording_studio_support",
             to: "recording_studio_support/controllers"
```

```js
// app/javascript/controllers/index.js
eagerLoadControllersFrom("controllers/recording_studio_support", application)
```

## [0.9.1] - 2026-09-09

Public help articles use a Badge → Title → description → date header, drop Related, and add an optional `description` field.

### Added
- Optional `description` text on `recording_studio_support_pages` (staff form field above Body; public PageTitle subtitle)
- Public article show Badge with the section title, Flatpack Timestamp for the publish/updated date, and PageNav Home (`home` icon, tooltip `"Home"`) to `/help`
- Dummy seeds set `description` on every help page and expand live Billing / invoice / API bodies with multi-section HTML and images

### Changed
- Public article show removes the Related block; controller no longer loads `@related_pages`
- Meta description prefers `description` when present, otherwise the body plain-text excerpt (`Body.meta_description`)
- Article date uses the same fallback as section cards (`publish_at` → recording `updated_at` → `created_at`)
- Article body pipeline renders TipTap `ol`/`ul` as Flatpack `List` (ordered steps keep markers, dense spacing; items omit List::Item padding so rows stay prose-tight); `blockquote` tips keep Flatpack list conversion and match article body text color
- Public article header uses stock Timestamp fallback for a calendar day (`Updated …`), a larger section Badge (`size: :lg`) wrapped in `w-fit` so it stays an inline chip, tighter Badge → Title → date spacing, a `-mb-6` wrap so PageTitle’s stock bottom margin does not open a wireframe gap before the date, and Flatpack ContentEditor content-surface classes (`flat-pack-content-editor-content`) for the article body with `mt-8` above and `mb-8 pb-8` below
- Dummy payment article seed uses a billing UI screenshot (`how-to-update-payment.jpg`) instead of a keyboard photo; tip copy sits in a blockquote with body-matching color

### Upgrade notes
- Run `bin/rails generate recording_studio_support:migrations` and `bin/rails db:migrate` for the `description` column
- Existing pages keep `description` nil until edited or re-seeded
- Public article body tip `blockquote` blocks use the same text color as the rest of the article (no muted/opacity treatment). Article body lists use Flatpack `List` markers without `List::Item` padding so steps sit tighter
- Hosts that overrode public or staff article show body wrappers should drop Tailwind `prose` and use `support_page_body_class` (Flatpack `flat-pack-content-editor-content`) so TipTap display typography matches ContentEditor
- Load `stylesheet_link_tag "flat_pack/content_editor"` beside `flat_pack/rich_text` so the content-surface styles apply (Propshaft does not expand the `@import` inside `flat_pack/application`)

## [0.9.0] - 2026-09-09

Staff Support moves under Admin. Public help stays on `/help`.

### Added
- Staff engine mount default `/admin/support` with `pages_path` matching that prefix
- Host redirect from `/support` (and nested bookmarks) to `/admin`
- Staff engine authorize uses the Admin access recording only (same bar as Admin)

### Changed
- Admin Support tables are the staff hub. Engine root `/admin/support` redirects to `/admin`
- Write, preview, Publish, trash, and TipTap uploads live under `/admin/support…`
- Workspace `:edit` no longer opens staff Support. Grant Accessible on the admin root
- `/admin/support` is never anonymous. Public browse is `/help` only
- Dummy mounts Support before Admin so `/admin/support` is not swallowed by `/admin`

### Upgrade notes
- Remount `RecordingStudioSupport::Engine` at `/admin/support` **before** `recording_studio_admin_for … at: "/admin"`
- Set `RecordingStudioSupport.configure { |c| c.pages_path = "/admin/support" }`
- Redirect `/support` to `/admin` (or drop the old mount)
- Switch to the admin root, then open `/admin`. Grant Accessible on AdminRoot
- Workspace editors without AdminRoot access lose the old `/support` write path. Public `/help` is unchanged

## [0.8.4] - 2026-09-09

Public help section show drops breadcrumb, adds PageNav Home, and uses interactive article cards.

### Changed
- Public `/help/sections/:slug` removes Flatpack Breadcrumb
- PageNav keeps history Back and adds a secondary Home control (home icon → `/help`, tooltip/aria `"Home"`) via host layout `content_for` keys
- Article cards use `style: :interactive` and `hover: :strong` (still full-width `Grid` `cols: 1`) with `gap: :lg`, Body `padding: :lg`, and white `theme: { background: "var(--color-white)" }`
- Public section Search uses Flatpack `size: :lg` (shared partial still defaults to `:md` for staff)
- Dummy `recording_studio/default_layout` maps `page_nav_secondary_anchor_*` to Flatpack `secondary_anchor_*`, and `page_nav_anchor_url` to `anchor_href`
- Dummy Tailwind utilities re-assert Flatpack `fp-card-hover-strong:hover` so strong hover is visible (Tailwind utilities were beating Flatpack’s `@layer components` hover rules)

### Upgrade notes
- No migrations or route changes
- Hosts with a `default_layout` override should wire `page_nav_secondary_anchor_url` / `_icon` / `_tooltip` into Flatpack PageNav `secondary_anchor_href` / `_icon` / `_tooltip`, and pass Close through `anchor_href` (Flatpack renamed away from `anchor_url`)
- Hosts using Cards with `hover: :strong` should copy the dummy’s `@layer utilities` `.fp-card-hover-strong:hover` override until Flatpack ships a kit fix
- Public `/help` homepage behavior stays as in 0.8.2 / 0.8.3; this release targets public section show

## [0.8.3] - 2026-09-09

Public `/help` section cards use a white background.

### Changed
- Public `/help` section Cards set Flatpack `theme: { background: "#ffffff" }` (still `style: :interactive`, `hover: :strong`)

### Upgrade notes
- No migrations or route changes
- If you overrode `public_pages/index`, pass the white Card `theme` (or keep your override intentionally)

## [0.8.2] - 2026-09-09

Public `/help` home is a welcoming entry: new title, larger search, interactive section cards.

### Changed
- Default `public_help_title` is **Hi, how can we help?** (install template and dummy initializer match)
- Public `/help` PageTitle drops the subtitle (config `public_help_subtitle` stays for hosts who still want it elsewhere)
- Public `/help` sections are interactive clickable Flatpack Cards in a Grid (`gap: :lg`, `style: :interactive`, `hover: :strong`, body `padding: :lg`) with a plain **N article(s)** line — no Badge, no shared `link_list` / `square_rows`
- Public `/help` Search uses Flatpack Search `size: :lg` (requires Flatpack `0.1.175+`); section and staff search stay the default `:md`
- Dummy / Gemfile pin Flatpack to `v0.1.177`
- Staff `/support` list + count Badge markup is unchanged

### Upgrade notes
- No migrations or route changes
- Hosts that hard-coded `public_help_title = "Help"` keep that string until they change the initializer
- Breadcrumbs that use `support_public_help_title` show the new default
- If you overrode `public_pages/index`, switch section rows to interactive Cards and drop `link_list` / page-count Badges on that page only
- Bump Flatpack to `v0.1.177` (or at least `0.1.175+` for Search `size:`). Public `/help` passes `size: :lg` on the shared search partial; remove any temporary Search class overrides for height/type

## [0.8.1] - 2026-09-08

Public help section show uses snippet cards, breadcrumbs, and an optional host contact slot.

### Added
- Public `/help/sections/:slug` shows Flatpack Breadcrumb (Help → section), PageTitle subtitle, in-section Search (`Search in {section}…`), a Flatpack Grid of clickable Card snippets with Timestamp, and EmptyState when nothing matches
- Optional host contact footer on the public section show via `public_contact_href` / `public_contact_label` (hidden when href is blank — gem stays chat-free by default)
- `public_section_subtitle` config (string or callable receiving the section) for the topic blurb; default is `Find answers in {title}.`
- `Body.snippet` plain-text excerpt (~120 characters) for card previews

### Changed
- Public section show drops the divided List + Published badge (live pages only; badge was redundant)
- Public section page nav backs to `/help` and omits Close
- Section search still filters pages in that section by title **and** body (`?q=`)
- Public `/help` section rows use square corners via Flatpack List + flush Card body (`square_rows`) instead of Flatpack List::Item’s default radius

### Upgrade notes
- No migrations or route changes
- To show a contact button on public section pages, set `RecordingStudioSupport.configure { |c| c.public_contact_href = "…"; c.public_contact_label = "Contact support" }`
- Optional: set `public_section_subtitle` to a string or `->(section) { … }` for per-topic blurbs
- Staff `/support/sections/...` is unchanged

## [0.8.0] - 2026-09-04

Dummy host sign-in uses Recording Studio Users auth screens. Support gem code is unchanged.

### Changed
- Dummy pins `recording_studio_user` `v0.9.0`, Accessible `v0.9.1`, Attachable `v0.5.1`, Admin `v2.0.2`, and Flatpack `v0.1.171`
- Dummy skips Devise sessions/registrations/passwords and mounts `recording_studio_user_auth_for :users` plus the Users engine
- Login is email-first (**Continue with email**), then password at `/users/sign_in/password`, on `layouts/recording_studio_user/auth` with `html data-theme="rounded"`
- Dummy Tailwind vendor linker includes `recording_studio_user` so auth layout classes (for example `min-h-dvh`) enter the build
- Dummy seeds admin via `RecordingStudioUser.create_user!` (`admin@admin.com` / `Password`)
- OTP stays off (`otp_enabled = false`). OmniAuth follows credentials only; no ENV secret fallbacks

### Upgrade notes
- Auth is host-owned. Do not add `recording_studio_user` to the Support gemspec
- In the host: add the Users gem, run `recording_studio_user:install` and `:migrations`, migrate, register `RecordingStudioUser::People`, `RecordingStudioUser::Profile`, and `RecordingStudioAttachable::Attachment`
- Replace host Devise session views with Users auth routes. Delete host `devise/sessions` overrides
- Gemspec ranges `accessible ~> 0.6` and `attachable ~> 0.4` already allow the dummy pins under pessimistic versioning

## [0.7.4] - 2026-09-07

Document admin/staff process flows after 0.7.3. Enforce workspace-root ownership on Support authorize.

### Added
- `docs/process-flows.md` — ownership (Accessible on the workspace root), CRUD surface × action × role matrix, Draft ↔ Live gaps, and versioning (revise/events vs gem semver). Planned follow-up order for later implementation
- Staff authorize loads the page/section (or create parent section) first, then checks Accessible on that content’s workspace root or AdminRoot. Cross-workspace edit/create/trash by UUID is forbidden
- Forbidden Support writes render a **No access** screen (status 403) instead of an empty body
- Unauthorized **edit** / **update** redirects to the page or section show instead of the No access screen

### Changed
- README Admin Support points at that process-flow picture
- `recordings_for_support_authorization` no longer falls back to the switched current root once a content root is known

### Upgrade notes
- No schema or route changes. Hosts that relied on “any `:edit` on the current workspace lets you mutate another workspace’s page by id” must grant Accessible on the page’s workspace (or AdminRoot) instead
- Read `docs/process-flows.md` before wiring more Admin/staff CTAs

## [0.7.3] - 2026-09-07

Staff Help hub can add pages and sections. Public section URLs use readable slugs. Staff show uses a Live/Draft status button beside Publish.

### Added
- Staff `/support` shows **New section** and **New page** for Accessible `:edit` users. Section show also offers **New page**
- `SupportSection#slug` for public section URLs (`/help/sections/:slug`). Generated from the title. No FriendlyId — Support owns the column, same idea as Publishable page slugs
- UUID bookmarks at `/help/sections/:uuid` redirect to the canonical slug URL
- Public article show lists **Related** published pages from the same section (Flatpack list under a horizontal rule)
- Public article `<title>` uses the page title; meta description uses plain text from the body (tags stripped, entities unescaped, truncated to 160)

### Changed
- Public `/help` index drops Close (Back only via default layout history)
- Public section and article shows still Close to `/help`
- `/support` and `/support/sections/:id` are readable without signing in; New section / New page / write screens stay Accessible `:edit`
- Logged-out `/support/sections/:id` omits the Published badge on page rows
- Accessible `:edit` users see drafts on `/support/sections/:id` (status badge + link to staff preview)
- Staff live pages show a **Live** or **Draft** status button between Publish and trash (no live alert banner)
- Staff Publish and trash sit in the same PageTitle row; trash is an icon-only ghost button
- Host public section route param is `:slug` (install generator updated)
- Section count and Published badges use Flatpack Badge `size: :xs`
- Dummy layouts declare `@layer theme, base, components, utilities` before Flatpack CSS so TipTap borders survive Tailwind preflight
- Public article body uses Flatpack PageTitle plus Flatpack ContentEditor content-surface classes for long-form TipTap display (no separate Content component)
- Help/support search uses Flatpack Search with a white (`--color-white`) field so it reads as enabled, not muted

### Upgrade notes
- Run `bin/rails generate recording_studio_support:migrations` and `bin/rails db:migrate` for the section `slug` column. Existing titles are backfilled
- Change the host route from `/help/sections/:id` to `/help/sections/:slug` **before** the Publishable mount. Staff `/support/sections/:id` stays on recording UUIDs
- Slugs overwrite when the section title changes. Old slug URLs 404; UUID bookmarks still redirect
- Do not add FriendlyId. Page public URLs stay Publishable `/help/:uuid/:slug`
- Hosts that forced login on every `/support` request can leave Devise `authenticate_user!` on the host ApplicationController; Support skips it for section index/show only
- Host layouts that load `flat_pack/rich_text` before Tailwind should declare `@layer theme, base, components, utilities` first so TipTap borders keep their width

## [0.7.2] - 2026-09-03

Dummy and host help screens use Flatpack's built-in rounded theme on `<html>`.

### Changed
- Dummy overrides `recording_studio/default_layout` so `<html data-theme="rounded">` is set. Core still puts `data-theme` on `<body>`; that is not enough for Flatpack component tokens (buttons stay the default purple/blue)
- Dummy layouts load Flatpack CSS in kit order: `flat_pack/variables`, `flat_pack/application`, `flat_pack/rich_text`, then Tailwind
- Login layout also loads `flat_pack/rich_text` and keeps the same html theme

### Upgrade notes
- Set `<html data-theme="rounded">` on the layout used by `/help`, `/support`, and `/admin`. Do not rely on core's body attribute
- Dummy's `test/dummy/app/views/layouts/recording_studio/default_layout.html.erb` is the host-side pattern. Copy that html attribute, not a custom theme
- Keep `UsesDefaultLayout`. Do not switch to `recording_studio_publishable/application` or a sidebar shell
- No schema or public API changes

## [0.7.1] - 2026-09-03

Cloud Agent Builds fetch Cursor skills at Build. Warm rebuilds skip the install steps when Ruby, bundle, and Postgres are already usable.

### Added
- `.cursor/environment.json`, `.cursor/install.sh`, `.cursor/fetch-skills.sh`, and `.cursor/start.sh`. Cloud Agent Builds load recording-studio-* skills and plugin `.mdc` rules
- Dummy `rails-server` and `tailwind-watch` terminals in `environment.json`

### Changed
- `.cursor/skills/` and `.cursor/rules/` are gitignored Build output. The pack is not vendored
- `.cursor/install.sh` skips apt, ruby-build, db:prepare, and tailwind when Ruby, bundle, and Postgres are already usable. A skippable provision failure does not fail the Build. `.cursor/fetch-skills.sh` always runs last

### Upgrade notes
- No host or schema changes. Rebuild the Cloud Agent environment with Draft off so Build loads the pack

## [0.7.0] - 2026-08-23

Help pages live in a section. Staff pick the section by moving the page.

### Added
- `RecordingStudioSupport::SupportSection` in this gem. Tree is host root → SupportSection → SupportPage
- Moveable on SupportPage through `.to`. Staff change section with `move_to!` (same root). No `section_id` column
- Orderable on SupportSection sorts its pages. Trashable on a section cascade-trashes its pages; empty sections trash cleanly
- Public `/help` lists sections. `/help/sections/:id` lists published pages only
- Staff `/support` lists sections. Staff and public section shows are the same reader list: published pages with a Published badge
- Admin Support hub has two family screens: Support pages and Support sections. Both are tables. The hub shows a page-count number widget
- Admin pages table keeps search, Published/Draft, section, Edit, Move, and New page
- Admin sections table has search, a Count column (`1` / `2`, every kept page in the section), Edit, and New section
- Body editor image upload at `POST /support/uploads` (returns `{ "url": "..." }`, same contract as Flatpack ContentEditor `upload_url`)
- Dummy seeds Billing, Developers, and Getting started. Existing pages sit under Getting started. Billing and Developers each have one live page so those lists are not empty
- Dummy GitHub pin `recording_studio_moveable` tag `3.0.0` and gemspec `~> 3.0`

### Changed
- SupportPage `allowed_parent_types` is SupportSection only, not Workspace. Break in place
- `Pages.create!` takes `parent_recording:` (the section). Writes still go through `record` / `revise` / `log_event!`
- Pictures live in the page body. SupportPage no longer includes Attachable or Orderable. No Pictures heading or image gallery
- Public show is a simple article: title, optional Updated line, and formatted body. No live/sign-in banners, no Edit/trash/Access
- Help Search placeholder is “Search support” on public and staff home and on section lists. Flatpack Search has no fill or height API, so the kit-default field is used
- Default Help subtitle is “Find an answer.” on public and staff home. Section show is the section name only
- Public and staff Help home search matches section names. Page search stays on a section show
- Public and staff section lists, and the page lists on section show, share one Flatpack List (`divider: true`) with a `chevron-right` trailing icon. The List sits in a Card body (Feature List kit pattern). No Read / Open buttons and no List border API
- Help home section rows show a Flatpack Badge with the published page count (`1` / `2`). Staff home uses the same published count as public
- Edit and New forms use two Flatpack Buttons (Save primary, Cancel secondary) in one row. Not a ButtonGroup and not a full-width Save
- Admin Support hub drops See every page, Latest pages, and the sections list widget

### Upgrade notes
- Register `"RecordingStudioSupport::SupportSection"` next to `"RecordingStudioSupport::SupportPage"`
- Run `bin/rails generate recording_studio_support:migrations` and `bin/rails db:migrate`
- Add `recording_studio_moveable`, `~> 3.0` (dummy GitHub tag `3.0.0`) and mount it at `/recording_studio_moveable`
- Enable Moveable only on Support pages: `include RecordingStudio::Capabilities::Moveable.to`
- Enable Orderable and Trashable on SupportSection. Do not enable Attachable or Publishable on the section
- Drop Attachable and Orderable from SupportPage. Put pictures in the body with the Flatpack rich-text editor (`preset: :content`, `uploads: { url: ... }`)
- Allow `img` (`src`, `alt`) in `Body.sanitize`
- Point `/help` and `/help/sections/:id` at the Support public controllers **before** mounting Publishable at `/`
- Create pages under a section. Move them with `recording.move_to!(new_parent: section, actor: current_user)`
- Open Admin tables at `/admin/screens/support_pages` and `/admin/screens/support_sections` (the old `help_pages` key is gone)
- Set `help_subtitle` and `public_help_subtitle` if you do not want “Find an answer.”
- Do not add a `section_id` column, a categories gem, a gallery on SupportPage, or a second Admin app

### Fixed
- Dummy host chrome gate also hides Sign out and Root Switchable on Moveable screens. Dummy does not copy the core default layout
- Dummy public, staff, and Admin help tests expect core layout `body[data-theme=rounded]`, not `html`

## [0.6.0] - 2026-08-21

### Changed
- Staff Edit and New live on the Admin help-pages table (every page, draft or live). Workspace `/support` and owner preview stay for reading and publish preview
- Edit and New still use the Support page controllers. Pages are found even when the current root is Admin, and staff with an admin-root grant can write. New pages still land under a workspace.
- Dummy Sign out and Root Switchable stay off Admin Support screens as well as Support screens. Access can stay on Admin
- Admin Support section keeps Latest pages and See every page. It drops the Help pages and Reads count cards
- Admin help-pages table adds search (title and body) and Published/Draft through the Admin table DSL. It hides the default Table data heading and row count

### Fixed
- RuboCop method-length on help configuration and modifier-if on the public help path helper
- Dummy `public_indexable` test uses unique titles so a seeded published sign-in page cannot double the result
- Dummy `test:dummy` prepares the test schema only (`RAILS_ENV=test`), so `db:prepare` does not seed the suite
- Admin table search test uses a unique title phrase so the seeded sign-in page body (“password”) cannot keep the row visible
- Dummy layout-head test expects the Support/Admin prefix gate, not `ApplicationController` only
- Dummy public and Admin help tests expect core layout `body[data-theme=rounded]`, not `html`

### Upgrade notes
- Open Edit and New from the Admin help-pages table. Take Edit off owner preview. Workspace `/support` stays for reading and publish preview
- Do not add a second mutation stack. The table still opens `/support/new` and `/support/:id/edit`
- Keep Sign out and Root Switchable off Support and Admin Support screens. Access can stay on Admin
- Drop Help pages and Reads count cards from the Admin Support hub. Keep Latest pages and See every page. Do not replace those cards with another total of the same fact
- Add search and Published/Draft on the Admin help-pages table with `table { filter ... }`. Hide the table heading and row count with the table DSL (`title` / `hide_count`). Do not add a custom search form or CSS hide

Logged-out people can read live help pages. Drafts stay hidden. Staff publish through Publishable.

### Added
- Publishable on `SupportPage` only through `.to` (`public_controller`, `public_action`, `public_layout`, `path`)
- Public help list at `/help` using `SupportPage.indexable`
- Public show through Publishable at `/help/:uuid/:slug`, with last updated from `publish_at`
- Staff draft preview on the authenticated show, plus a Publish button to Publishable's management screen
- Dummy GitHub pin `recording_studio_publishable` tag `v0.2.0` and gemspec `~> 0.2`
- Dummy seed publishes “How do I sign in?” and leaves “How do I change my password?” as a draft
- Host-configurable help titles and subtitles on `RecordingStudioSupport.configure`
- Public `/help` search of indexable pages (title + body ILIKE) with the same full-width Flatpack Search widget as staff

### Changed
- Dummy mounts Publishable at `/`
- Public and staff help use Recording Studio's default layout (`UsesDefaultLayout` / `recording_studio/default_layout`). Publishable `public_layout` points there. Do not use `recording_studio_publishable/application`.
- Support screens keep default-layout back/close only. Dummy Sign out and Root Switchable stay off those screens.
- Staff and public help lists use `FlatPack::Search::Component` at `max_width: :none`

### Upgrade notes
- Add `recording_studio_publishable`, `~> 0.2` (dummy GitHub tag `v0.2.0`)
- Run `bin/rails generate recording_studio_publishable:install` (or mount the engine at `/` and run its migrations)
- Register `"RecordingStudioPublishable::Publishable"` in `RecordingStudio.configure`
- Enable Publishable only on Support pages:

```ruby
include RecordingStudio::Capabilities::Publishable.to(
  public_controller: "recording_studio_support/public_pages",
  public_action: :show,
  public_layout: "recording_studio/default_layout",
  path: "/help/:uuid/:slug"
)
```

- Point `/help` at `RecordingStudioSupport::PublicPagesController.action(:index)`
- Use `SupportPage.indexable` / `indexable?` for public lists. Do not copy that logic
- Keep public and staff screens on `UsesDefaultLayout`. Point Publishable `public_layout` at `recording_studio/default_layout`. Do not use Publishable's own application layout. Do not enable Publishable on Folder or Page just because the gem is installed
- Set help copy on `RecordingStudioSupport.configure` (`help_title`, `help_subtitle`, `public_help_title`, `public_help_subtitle`, `admin_help_title`, `admin_help_subtitle`) if the defaults are not your words
- Keep Sign out and Root Switchable off Support screens. Core owns back/close
- Point public `/help?q=` at `Pages.public_indexable(query:)`. Do not add Elasticsearch or a new search gem
- Do not add tickets, email, messaging, Embeddable, Users, Billing, Webhooks, Notifications, or `recording_studio_api` in this slice

## [0.5.0] - 2026-08-21

Staff can write and read help pages, and open an Admin Support section. Still no public pages or Publishable.

### Added
- Authenticated Support screens at `/support`: list, show, new, and edit
- Help index search (`q`) with a full-width Flatpack Search and SQL ILIKE on title and body
- Configurable Help and Admin section titles on `RecordingStudioSupport.configure`
- Admin Support section and help-pages screen with page count, latest pages, and reads
- Page reads stored as logs (`recording_studio_support_page_views`), not extra pages
- Dummy AdminRoot, `/admin` mount, workspace grants, two seeded help pages, and one image child
- Gemspec pin `recording_studio_admin ~> 2.0` (dummy GitHub tag `2.0.0`)
- Install generator mounts `/support` and enables `section :support` on an existing admin root

### Changed
- Dummy Tailwind also scans Admin and Support gem views so admin widgets and help screens get Flatpack utilities
- Support screens keep core default-layout back/close only. Dummy Sign out and Root Switchable stay off those screens
- Dummy uses core `recording_studio/default_layout` (no host copy). Login keeps `html data-theme="rounded"`; core puts `rounded` on `<body>`
- Page body uses Flatpack `TextArea` `rich_text: true` (headings and lists). Images stay Attachable children. Show renders sanitized HTML.
- Dummy Stimulus registers Flatpack's nested TipTap controller (`flat-pack--tiptap`) so the body editor hydrates on first paint

### Upgrade notes
- Add `recording_studio_admin`, `~> 2.0` (dummy GitHub tag `2.0.0`)
- Run `bin/rails generate recording_studio_support:install` (or mount `RecordingStudioSupport::Engine` at `/support`)
- Run `bin/rails generate recording_studio_support:migrations` for the page-view log table
- Enable `section :support` on your admin root and mount `recording_studio_admin_for` at `/admin`
- Grant Accessible access on the workspace root for help screens and on the admin root for `/admin`
- Set Help copy on `RecordingStudioSupport.configure` (`pages_title`, `pages_subtitle`, `admin_section_title`, `admin_section_subtitle`)
- Keep Sign out and Root Switchable off Support screens. Dummy may still put them in `recording_studio/_default_layout_head.html.erb` for host pages, but not for `RecordingStudioSupport::ApplicationController`
- Hosts that want the body editor to boot should follow Flatpack's install pins for `flat_pack/tiptap` and register `controllers/flat_pack/tiptap_controller` as `flat-pack--tiptap` in Stimulus (lazy load is not enough on first paint). Dummy does this in `app/javascript/controllers/index.js`. This is Flatpack rich text, not Trix, Action Text, or a new editor gem
- Do not add Publishable, public pages, public search, or `recording_studio_api` in this slice

## [0.4.0] - 2026-08-21

Support pages can hold image children, move to trash, and sort those images. Folder and Page in a host still stay plain unless that host opts them in.

### Added
- Attachable, Trashable, and Orderable on `RecordingStudioSupport::SupportPage` through `.to` / `include_for`
- Gemspec pins `recording_studio_attachable ~> 0.4`, `recording_studio_trashable ~> 0.4`, and `recording_studio_orderable ~> 0.2`
- Dummy GitHub tags Attachable `0.4.0`, Trashable `0.4.0`, and Orderable `0.2.0`

### Upgrade notes
- Add the three mixin gems next to Support. GitHub hosting is not a reason to skip gemspec pins.
- Point dummy or host Gemfiles at Attachable `0.4.0`, Trashable `0.4.0`, and Orderable `0.2.0`.
- Run each mixin gem's migrations generator, plus Active Storage if the host does not have it yet.
- Keep `include RecordingStudio::Capabilities::Attachable.to(...)`, `Trashable.to`, and `Orderable.to(...)` on Support pages only. Do not copy that onto Folder or Page just because the gems are installed.
- Images are Attachable children. Do not add a support image type or put files in the page body.
- This slice still has no public pages, admin, Publishable, or API.

## [0.3.0] - 2026-08-21

First product release of Recording Studio Support. Staff write help pages under a workspace. People help themselves. No tickets, inbox, or chat.

### Added
- `RecordingStudioSupport::SupportPage` nested recordable under the host root (`Workspace` in dummy)
- Title and body on the page snapshot table `recording_studio_support_pages`
- Dummy seed for one support article
- Gemspec dependencies `recording_studio`, `~> 4.2` and `recording_studio_accessible`, `~> 0.6`

### Changed
- Renamed the engine from the addon template to `recording_studio_support`
- Dummy GitHub tags: Recording Studio `v4.2.0`, Accessible `v0.6.1`, Root Switchable `v0.5.0`, FlatPack `v0.1.133`

### Removed
- Leftover template identity in the public README and gemspec
- Dummy starter docs pages
- Template example capability mixin
- Engine sample home controller

### Upgrade notes
- Point host and dummy Gemfiles at Recording Studio `v4.2.0` and Accessible `v0.6.1`
- Declare `spec.add_dependency "recording_studio", "~> 4.2"` and `spec.add_dependency "recording_studio_accessible", "~> 0.6"`
- Register `"RecordingStudioSupport::SupportPage"` in `RecordingStudio.configure`
- Install engine migrations and keep writes on `record` / `revise` / `log_event!`
- Do not enable Publishable, Attachable, Trashable, Orderable, or API in this slice

## [0.2.0] - 2026-08-21

Addon starting point on Recording Studio 4.x, before this repo became Support.

### Added
- Gemspec dependency `recording_studio`, `~> 4.1`
- Dummy host wiring for Accessible (`enable_capability(:accessible, on: Workspace)`)
- `bin/rename_gem` leftover-identity rewrite/verification for README, homepage, and changelog URLs

### Changed
- Dummy GitHub tags: Recording Studio `v4.2.0`, Accessible `v0.6.0`, Root Switchable `v0.5.0`, FlatPack `v0.1.133`
- Dummy authenticated layout is Recording Studio's default layout plus FlatPack CSS/JS; Devise keeps its own sign-in layout
- Dummy app security pins: Rails `8.1.3.1`, `json` `2.21.2`, `mail` `2.9.1`, Brakeman `8.0.6`
- Require `RecordingStudio::Hooks` and `RecordingStudio::Services::BaseService` from core instead of shipping copies

### Removed
- Copied Hooks and BaseService files
- Product-shipped example service
- Custom `flat_pack_sidebar` authenticated shell

### Upgrade notes
- Point dummy or host Gemfiles at Recording Studio `v4.2.0` (not `recording_studio/v3.0.0`)
- Add `spec.add_dependency "recording_studio", "~> 4.1"` to addon gemspecs
- Include `RecordingStudio::UsesDefaultLayout` (or set `layout "recording_studio/default_layout"`) for authenticated screens
- Delete any copied Hooks or BaseService files and require the core classes
- Keep recordable declarations; they are required
- If Accessible is bundled, call `RecordingStudio.enable_capability(:accessible, on: Workspace)` (or your root type)

## [0.1.2] - 2026-07-21

### Changed
- Bumped the dummy app FlatPack dependency from `v0.1.33` to `v0.1.129`

## [0.1.1] - 2026-04-28

### Changed
- Bumped the dummy app FlatPack dependency from `0.1.2` to `0.1.33` and pinned it by tag in `test/dummy/Gemfile`

## [0.1.0] - 2025-12-04

### Added
- Initial release
- Rails mountable engine structure
- PostgreSQL with UUID primary keys support
- TailwindCSS v4 integration
- GitHub Codespaces devcontainer configuration
- Docker Compose setup with PostgreSQL and Redis
- Install generator for host applications
- Comprehensive README and documentation
- Basic test suite with Minitest

[Unreleased]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.47.0...HEAD
[0.47.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.46.0...v0.47.0
[0.46.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.45.0...v0.46.0
[0.45.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.44.0...v0.45.0
[0.44.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.43.7...v0.44.0
[0.43.7]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.43.6...v0.43.7
[0.43.6]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.43.5...v0.43.6
[0.43.5]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.43.4...v0.43.5
[0.43.4]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.43.3...v0.43.4
[0.43.3]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.43.2...v0.43.3
[0.43.2]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.43.1...v0.43.2
[0.43.1]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.43.0...v0.43.1
[0.43.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.42.6...v0.43.0
[0.42.6]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.42.5...v0.42.6
[0.42.5]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.42.4...v0.42.5
[0.42.4]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.42.3...v0.42.4
[0.42.3]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.42.2...v0.42.3
[0.42.2]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.42.1...v0.42.2
[0.42.1]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.42.0...v0.42.1
[0.42.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.41.1...v0.42.0
[0.41.1]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.41.0...v0.41.1
[0.41.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.40.1...v0.41.0
[0.38.4]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.38.3...v0.38.4
[0.38.3]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.38.2...v0.38.3
[0.38.2]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.38.1...v0.38.2
[0.38.1]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.38.0...v0.38.1
[0.38.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.37.0...v0.38.0
[0.37.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.36.0...v0.37.0
[0.36.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.35.3...v0.36.0
[0.35.3]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.35.2...v0.35.3
[0.35.2]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.35.1...v0.35.2
[0.35.1]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.35.0...v0.35.1
[0.35.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.34.1...v0.35.0
[0.34.1]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.34.0...v0.34.1
[0.34.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.33.2...v0.34.0
[0.33.2]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.33.1...v0.33.2
[0.33.1]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.33.0...v0.33.1
[0.33.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.32.2...v0.33.0
[0.32.2]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.32.1...v0.32.2
[0.32.1]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.32.0...v0.32.1
[0.32.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.31.0...v0.32.0
[0.31.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.30.0...v0.31.0
[0.30.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.29.0...v0.30.0
[0.29.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.28.0...v0.29.0
[0.28.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.27.1...v0.28.0
[0.27.1]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.27.0...v0.27.1
[0.27.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.26.0...v0.27.0
[0.24.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.23.2...v0.24.0
[0.23.2]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.23.1...v0.23.2
[0.23.1]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.23.0...v0.23.1
[0.23.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.22.0...v0.23.0
[0.22.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.21.0...v0.22.0
[0.21.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.20.0...v0.21.0
[0.20.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.19.0...v0.20.0
[0.19.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.18.0...v0.19.0
[0.18.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.17.0...v0.18.0
[0.17.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.16.1...v0.17.0
[0.16.1]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.16.0...v0.16.1
[0.16.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.15.0...v0.16.0
[0.15.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.14.0...v0.15.0
[0.14.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.13.0...v0.14.0
[0.13.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.12.0...v0.13.0
[0.12.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.11.0...v0.12.0
[0.11.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.10.0...v0.11.0
[0.9.8]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.9.7...v0.9.8
[0.9.7]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.9.6...v0.9.7
[0.9.6]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.9.5...v0.9.6
[0.9.5]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.9.4...v0.9.5
[0.9.4]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.9.3...v0.9.4
[0.9.3]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.9.2...v0.9.3
[0.9.2]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.9.1...v0.9.2
[0.9.1]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.9.0...v0.9.1
[0.9.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.8.4...v0.9.0
[0.8.4]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.8.3...v0.8.4
[0.8.3]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.8.2...v0.8.3
[0.8.2]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.8.1...v0.8.2
[0.8.1]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.8.0...v0.8.1
[0.8.0]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.7.4...v0.8.0
[0.7.4]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.7.3...v0.7.4
[0.7.3]: https://github.com/bowerbird-app/RecordingStudio_support/compare/v0.7.2...v0.7.3
[0.7.2]: https://github.com/bowerbird-app/RecordingStudio_support/releases/tag/v0.7.2
[0.7.1]: https://github.com/bowerbird-app/RecordingStudio_support/releases/tag/v0.7.1
[0.7.0]: https://github.com/bowerbird-app/RecordingStudio_support/releases/tag/v0.7.0
[0.6.0]: https://github.com/bowerbird-app/RecordingStudio_support/releases/tag/v0.6.0
[0.5.0]: https://github.com/bowerbird-app/RecordingStudio_support/releases/tag/v0.5.0
[0.4.0]: https://github.com/bowerbird-app/RecordingStudio_support/releases/tag/v0.4.0
[0.3.0]: https://github.com/bowerbird-app/RecordingStudio_support/releases/tag/v0.3.0
[0.2.0]: https://github.com/bowerbird-app/RecordingStudio_support/releases/tag/v0.2.0
[0.1.2]: https://github.com/bowerbird-app/RecordingStudio_support/releases/tag/v0.1.2
[0.1.1]: https://github.com/bowerbird-app/RecordingStudio_support/releases/tag/v0.1.1
[0.1.0]: https://github.com/bowerbird-app/RecordingStudio_support/releases/tag/v0.1.0
