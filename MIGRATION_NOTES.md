# Upgrade notes

## 0.47.0

Support team notices use `:support_message_received`. Messages keeps `:message_received`.

### Host app

1. Bump `recording_studio_support` to `0.47.0`. There is no Support migration.
2. Install `recording_studio_messages` `>= 0.60.0`, `< 2.0` (dummy tag `v0.60.0`) and `recording_studio_notifications` `>= 0.32.0`, `< 2.0` (dummy tag `v0.32.2`). Messages 0.60 requires Accessible `>= 0.69.1`. Dummy pins Accessible `v0.69.1`.
3. Copy any Messages migrations the host has not run since 0.49 (public-contact sends, blank conversation titles, client tokens, public-contact IP attempts). Notifications 0.25 through 0.32 needs no migration. Support adds none.
4. Add `notification_type: RecordingStudioSupport::SUPPORT_MESSAGE_RECEIVED_TYPE` to `register_message_center` for `RecordingStudioSupport::Messages::SUPPORT_MOUNT_KEY` in the same bump. Without that option, support-team notices fall back to Messages `:message_received` (in-app only).
5. `audience: :admin` badges the Support messages row and hides it from notification settings unless the recipient has Accessible `:view` on `AdminRoot`. Customers continue receiving `:message_received_personal` ("Your messages").
6. Existing `:message_received` preferences are not copied to `:support_message_received`. People on the support team set Support messages channels themselves.
7. Copy `recording_studio.support.notifications.support_message_received` into each host locale. English label is "Support messages". Keep `recording_studio.support.notifications.message_received.*` so historical rows that stored those keys still render.

### Verify

```bash
bundle exec ruby -Itest test/messages_inbox_test.rb
cd test/dummy && bundle exec rails test test/models/support_ticket_notices_test.rb test/integration/support_notification_settings_test.rb
```

## 0.46.0

Public `/help` and section pages emit search tags. Sitemaps can list those pages when the host loads that gem.

### Host app

1. Bump `recording_studio_support` to `0.46.0`. There is no Support migration.
2. Require `recording_studio_publishable` `>= 1.15.0`, `< 2.0`. Dummy pins `v1.15.1`. That release adds `layout_slots: true` on `publishable_head_tags` and `seo_head_tags`.
3. `/help` and `/help/sections/:slug` now print title, description, canonical, Open Graph, and robots tags. Canonical and `og:url` omit `?q=`. A search page sends `noindex,follow`.
4. If you overrode `public_pages/index` or `public_sections/show`, call `seo_head_tags` with the clean help or section path. Pass `robots: "noindex,follow"` when `q` is present.
5. Public article show still uses `support_public_page_seo`. That helper now calls `publishable_head_tags(layout_slots: true, parent_recordable:, description:)`. Keep the description fallback (saved SEO description, then page description, then body excerpt) and the title fallback when a page has no publishable record.
6. Sitemaps is optional. Support registers `:support_help` only when `RecordingStudioSitemaps` is defined. Do not add `recording_studio_sitemaps` to the Support gemspec. After you install Sitemaps, rebuild the sitemap so `/help` and kept sections with a published article appear.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/public_support_pages_test.rb test/models/support_help_sitemaps_test.rb
```

## 0.45.0

`/help` search lists published articles. Search fields use Flatpack's own styling.

### Host app

1. Bump `recording_studio_support` to `0.45.0`. There is no Support migration.
2. `GET /help` with no query still lists sections. `GET /help?q=` lists published articles whose title or body matches, across kept sections. Drafts and trashed articles stay hidden.
3. If you overrode `public_pages/index`, show article cards for a query and keep the section grid when the query is blank.
4. Remove copied `--search-input-background-color`, `--search-input-border-color`, and `--search-padding-*` overrides. Direct `FlatPack::Search::Component` renders use `round: true`. `instant_search_field` does not take `round`.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/public_support_pages_test.rb test/models/support_pages_domain_test.rb
```

## 0.44.0

Signed-in Contact support can open in a navigable Flatpack modal. Full-page `/help/messages` stays the default.

### Host app

1. Bump `recording_studio_support` to `0.44.0`. There is no Support migration.
2. Leave `config.contact_modal` unset or `false` to keep the current full-page contact flow.
3. To opt in, set `contact_modal = true` and keep `public_contact_href` at `/help/messages`. Public help pages mount the modal for the chat list and Start a chat form. Opening `/help/messages/:id` stays a full page. For Contact support on other host pages, render `<%= support_contact_modal %>` in the layout or `recording_studio/_default_layout_body_end`. Include `RecordingStudioSupport::ApplicationHelper` if the host layout does not already. Eager-load `controllers/recording_studio_support`.
4. Pin Flatpack `>= 0.5.12` so `FlatPack::Modal::Component` accepts `navigable: true` and `src:`.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/contact_modal_test.rb test/integration/support_inbox_test.rb
```

## 0.43.7

Customers no longer pick ticket priority. New chats and public API/MCP opens start at `normal`.

### Host app

1. Bump `recording_studio_support` to `0.43.7`. There is no Support migration.
2. The customer Start a chat form no longer shows Priority. Public `POST /support_tickets` and `open_support_ticket` take `subject` and `body`. A sent `priority` is ignored. Staff still change priority on operations screens and `PATCH /support_tickets/:id`.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_inbox_test.rb test/integration/support_tickets_api_test.rb
```

## 0.43.6

A signed-in person with no support chats sees the new chat form on `/help/messages`.

### Host app

1. Bump `recording_studio_support` to `0.43.6`. There is no Support migration.
2. Empty `/help/messages` now renders Start a chat on that URL. Back and Cancel go to `/help`. `/help/messages/new` still backs to the list.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_inbox_test.rb test/integration/customer_i18n_test.rb
```

## 0.43.5

Operations page reads return the current publishing and SEO snapshot.

### Host app

1. Bump `recording_studio_support` to `0.43.5`. There is no Support migration.
2. Operations `GET` page list, show, and nested section pages now include `status`, `slug`, schedule, SEO, social, `publishable_recording_id`, and `public_url`. Public page list, show, and search are unchanged.

## 0.43.4

Operations can update support page publishing and SEO. Public help pages print those saved tags.

### Host app

1. Bump `recording_studio_support` to `0.43.4`. There is no Support migration.
2. Require Recording Studio `>= 7.15.0`. Public help pages set Core's `:document_title`, `:og_title`, `:og_description`, `:og_type`, and `:og_url` slots. The visible heading stays `content_for(:title)`.
3. Operations MCP `include_tools(*RecordingStudioSupport::McpCopy.tool_names(api: :operations))` now includes `update_support_page_publishing`. The public server does not. `publish_support_page` still only publishes.
4. A host that still copies Recording Studio's default layout should read those slots with `recording_studio_layout_content`. Hosts on Core's layout need no layout copy.

## 0.43.3

The public help article section badge is left-aligned under the title.

### Host app

1. Bump `recording_studio_support` to `0.43.3`. There is no Support migration. No host action.

## 0.43.2

`:message_received` lists Push as an opt-in channel.

### Host app

1. Bump `recording_studio_support` to `0.43.2`. There is no Support migration. No host action. People can enable Push for Message received in Notification preferences.

## 0.43.1

The staff page trash button in the top nav uses the default medium button size.

### Host app

1. Bump `recording_studio_support` to `0.43.1`. There is no Support migration. No host action.

## 0.43.0

API output fields are typed. Support requires Recording Studio API 1.31.0.

### Host app

1. Bump `recording_studio_support` to `0.43.0`. There is no Support migration.
2. Require `recording_studio_api` `>= 1.31.0`, `< 2.0`. Declare `root_type` on every API. Public is the workspace root. Operations is the admin root.
3. Stop passing `api:` to `ProvisionApiClient`. The access point's root type picks the API. A workspace access point cannot hold an operations client.

## 0.42.6

Signed-in new and conversation pages keep the back arrow. Close is only the inbound `return_to` X.

### Host app

1. Bump `recording_studio_support` to `0.42.6`. There is no Support migration.
2. `/help/messages/new` and `/help/messages/:id` still link back to the ticket list. They do not pass a close/anchor href. Flatpack shows Close when `?return_to=` is a local URL.

### Verify

```bash
bundle exec ruby -Itest test/pages_test.rb
cd test/dummy && bundle exec rails test test/integration/support_inbox_test.rb -n "/return_to|opens a ticket/"
```

## 0.42.5

Ticket list accepts status, priority, and a subject search. Page body on MCP lists the HTML tags it keeps. Section page order has named tools.

### Host app

1. Bump `recording_studio_support` to `0.42.5`. There is no Support migration.
2. `GET` support tickets accepts `q` (subject, case-insensitive), `filter[status]` (`open` or `resolved`), and `filter[priority]` (`low`, `normal`, or `high`). The list schema advertises only those two filters, with those enums. `sort` is still `subject` or `created_at`. Any other filter key is `invalid_input`.
3. `create_support_page` and `update_support_page` describe `body` as sanitized HTML and list `Body::TAGS`. The list is generated from that constant.
4. Operations MCP `include_tools(*RecordingStudioSupport::McpCopy.tool_names(api: :operations))` now includes `reorder_support_section_pages` and `move_support_page_position`. Those call the existing section `reorder` and `move_position` actions. They are not on the public server.

### Verify

```bash
bundle exec ruby -Itest test/mcp_copy_test.rb
cd test/dummy && bundle exec rails test test/integration/support_tickets_api_test.rb test/integration/support_api_test.rb -n "/ticket_index_filters|ticket_index_rejects|open_support_ticket_mcp|reorder_section_pages/"
```

## 0.42.4

Staff headings keep apostrophes. Advanced settings uses the bordered Flatpack collapse.

### Host app

1. Bump `recording_studio_support` to `0.42.4`. There is no Support migration.
2. A host that copied Recording Studio's default layout and calls `.strip` on `content_for(:title)` or `content_for(:subtitle)` should mark the stripped string HTML-safe when the buffer was safe. `content_for` has already escaped it. Stripping drops that safety, and PageTitle escapes again. The stock Recording Studio layout still does that. This dummy fork keeps the safety.
3. The page form no longer passes `border: false` on Advanced settings. Collapse's default border matches the rounded fields above it.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_pages_ui_test.rb
bundle exec ruby -Itest test/pages_test.rb test/support_page_icon_test.rb
```

## 0.42.3

Declared Support response schemas still publish on Recording Studio API 1.28.0.

### Host app

1. Bump `recording_studio_support` to `0.42.3`. There is no Support migration.
2. API 1.22.0 through 1.26.5 still publish a declared schema through private `Lookup#documented_schema`. API 1.27.0 and 1.28.0 publish a declared 200 `application/json` schema through `RecordResponseSchema.explicit_schema`. Lookup `output_schema` uses that schema.
3. Do not pass `target: :public_published` on Support registrations. That API 1.28 option is for a published recording in another root. Support does not set it. Handlers, inputs, and access checks are unchanged.
4. Page schemas still list `title`, `description`, `icon`, and `body`. They do not list a draft or status field.
5. Development and the dummy stay on API `v1.22.0`. The Gemfile range is already `>= 1.22.0`, `< 2.0`. API 1.26.0 and later require `root_type` on every API, remove `api_management_authorization_required`, and drop `api:` from `ProvisionApiClient`. This dummy still provisions an operations client on a workspace access point.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_response_schemas_test.rb
bundle exec ruby -Itest test/response_schemas_test.rb
```

## 0.42.2

OpenAPI and MCP lookup list Support response fields on Recording Studio API 1.27.0 as well as on 1.22.0 through 1.26.5.

### Host app

1. Bump `recording_studio_support` to `0.42.2`. There is no Support migration.
2. API 1.22.0 through 1.26.5 still publish a declared schema through private `Lookup#documented_schema`. API 1.27.0 publishes a declared 200 `application/json` schema through `RecordResponseSchema.explicit_schema`. Lookup `output_schema` uses that schema. An older API keeps the previous registration and still boots.
3. Page schemas still list `title`, `description`, `icon`, and `body`. They do not list a draft or status field.
4. Development and the dummy stay on API `v1.22.0`. API 1.26.0 requires `root_type` on every API and drops `api:` from `ProvisionApiClient`. This dummy still provisions an operations client on a workspace access point.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_response_schemas_test.rb
bundle exec ruby -Itest test/response_schemas_test.rb
```

## 0.42.1

Support API actions declare the JSON they return, so OpenAPI and MCP docs list those fields.

### Host app

1. Bump `recording_studio_support` to `0.42.1`. There is no Support migration.
2. An API that reads `responses` on endpoint OpenAPI shows the new schemas. An older API keeps the previous registration and still boots.
3. Page schemas list `title`, `description`, `icon`, and `body`. They do not list a draft status. Drafts stay hidden by the existing filters.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_response_schemas_test.rb
bundle exec ruby -Itest test/response_schemas_test.rb
```

## 0.42.0

Ticket notices go to direct members of that conversation. Staff who reply join the group. Inbox visibility does not change.

### Host app

1. Bump `recording_studio_support` to `0.42.0`. There is no Support migration.
2. Install `recording_studio_messages` `>= 0.49.0`, `< 2.0` (dummy tag `v0.49.0`). Notifications can stay `>= 0.25.0`, `< 2.0`. Messages 0.49 itself needs Notifications `>= 0.25.0`, `< 1`.
3. Run an ActiveJob backend. `send_message` enqueues `NotifyGrantedActorsJob` after commit. Inline `:async` is enough in development. Production needs a worker.
4. Replace `Tickets::GrantCustomerEdit` with `Tickets::GrantEdit`. The old constant is removed, not aliased. `GrantEdit` is the grant for the customer on open and for staff who join on reply.
5. A new ticket does not notify staff. A staff reply seats that person and notifies the customer. Later customer messages notify seated staff. A joined person stays on the group. There is no un-join. A support-team opener is not seated by `open!`. An ApiClient reply does not join. If `GrantEdit` raises from `after_send`, the reply rolls back with it.
6. Untagged groups on the `:support` mount keep inherited notices. Ticket-only recipient and join hooks use `Tickets.tickets_by_group_id`.

### Verify

```bash
bundle exec ruby -Itest test/messages_inbox_test.rb test/recording_studio_support_test.rb
cd test/dummy && bundle exec rails test test/models/support_ticket_test.rb test/models/support_ticket_notices_test.rb test/integration/support_inbox_test.rb test/integration/support_ticket_messages_api_test.rb
```

## 0.41.1

Ticket open commits the ticket conversation before the first message notify. Public ticket member actions check Accessible `:view` on that ticket's group.

### Host app

1. Bump `recording_studio_support` to `0.41.1`. There is no Support migration.
2. Recipients are unchanged: everyone with effective `:view` on the conversation, including inherited staff. Support does not pass a Messages audience.
3. If the first message fails after the ticket commits, the ticket, group, and grant stay with no messages. There is no cleanup.

### Verify

```bash
bundle exec ruby -Itest test/support_ticket_test.rb test/api_test.rb
cd test/dummy && bundle exec rails test test/models/support_ticket_test.rb test/integration/support_ticket_messages_api_test.rb test/integration/support_tickets_api_test.rb
```

## 0.41.0

Message-received notices take their title, body, and trigger from registration. Email stays a default channel.

### Host app

1. Drain queued notify and fan-out jobs before you deploy. A queued job that still includes `title_key` raises.
2. Bump `recording_studio_support` to `0.41.0`. There is no Support migration and no data migration.
3. Install `recording_studio_notifications` `>= 0.25.0`, `< 2.0` (dummy tag `v0.25.0`) and `recording_studio_messages` `>= 0.47.0`, `< 2.0` (dummy tag `v0.47.0`).
4. Copy `title`, `body`, and `trigger` under `recording_studio.support.notifications.message_received` into each host locale. English title is "New message". `body` is `"%{body}"`. The trigger is "Sent when someone sends a message in a conversation you can open."

### Verify

```bash
bundle exec ruby -Itest test/messages_inbox_test.rb test/locales_test.rb
cd test/dummy && bundle exec rails test test/integration/support_inbox_test.rb
```

## 0.40.1

Docs sidebar grouping and Support Ticket wording.

### Host app

1. Bump `recording_studio_support` to `0.40.1`.
2. There is no Support migration. Re-pin the gem.
3. Ticket message tools stay `list_support_ticket_messages`, `reply_to_support_ticket`, `mark_support_ticket_read`, and `count_unread_support_tickets`. They now use the OpenAPI tag and group Support Ticket. There is no Support Messages group.
4. Public page list, show, and search use the OpenAPI group Support Pages. Scalar still labels the page collection Support Page. Operations pages stay in Support. Tool titles such as Create support page are unchanged.
5. Support Ticket type docs and Open support ticket include `if you have a question. Open a support ticket`.

### Verify

```bash
bundle exec ruby -Itest test/mcp_copy_test.rb test/operation_docs_test.rb test/api_test.rb
cd test/dummy && bundle exec rails test test/integration/support_operation_docs_test.rb test/integration/support_ticket_messages_api_test.rb
```

## 0.40.0

Message-received preference text comes from Support's locale. Notifications 0.23 rejects stored title and body text.

### Host app

1. Bump `recording_studio_support` to `0.40.0`.
2. There is no Support migration. Re-pin the gem.
3. Install `recording_studio_notifications` `>= 0.23.0`, `< 2.0` (dummy tag `v0.23.0`) and `recording_studio_messages` `>= 0.45.0`, `< 2.0` (dummy tag `v0.45.0`).
4. Run `bin/rails generate recording_studio_notifications:migrations`, then `bin/rails db:migrate`. Migration `20261203010000` deletes every notification, delivery, and reply. Preference rows stay. `down` is irreversible.
5. Copy `recording_studio.support.notifications.message_received.label` and `recording_studio.support.notifications.message_received.description` into each host locale. English is "Message received" and "A new message arrived in a conversation you can see."
6. Customer and staff threads render Messages `message_center`. A host that targeted the Turbo frame `messages-desk-panel` should use `messages-message-center-panel`.

### Verify

```bash
bundle exec ruby -Itest test/messages_inbox_test.rb test/locales_test.rb
cd test/dummy && bundle exec rails test test/integration/support_inbox_test.rb
```

## 0.39.4

Support team screens under `/admin/support` follow the host locale.

### Host app

1. Bump `recording_studio_support` to `0.39.4`.
2. No Support migration. Re-pin the gem.
3. Copy the new `recording_studio.support` keys for pages, sections, inbox, uploads, forbidden, icons, actions, and errors from `config/locales/en.yml` into each host locale. That includes `pages.body_placeholder`. English screens stay the same when those keys are missing. The site-admin hub stays English. Article titles and bodies stay data.

### Verify

```bash
bundle exec ruby -Itest test/locales_test.rb
cd test/dummy && bundle exec rails test test/integration/support_pages_ui_test.rb test/models/support_icon_test.rb test/models/support_sections_domain_test.rb
```

## 0.39.3

The staff inbox status menu uses the same status translations as the customer thread.

### Host app

1. Bump `recording_studio_support` to `0.39.3`.
2. No Support migration. Re-pin the gem.
3. English menu labels stay "Open" and "Resolved". A host that translates `recording_studio.support.messages.statuses.*` now sees those strings on the staff inbox status menu.

### Verify

```bash
bundle exec ruby -Itest test/messages_inbox_test.rb
```

## 0.39.2

Customer `/help/messages` list is titled "Your Support HQ".

### Host app

1. Bump `recording_studio_support` to `0.39.2`.
2. No Support migration. Re-pin the gem.
3. The customer list title and document title are "Your Support HQ". The list subtitle is gone. The button stays "Start a chat". Hosts that translate `recording_studio.support.messages.title` should update that string and drop `messages.subtitle`.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_inbox_test.rb:50 test/integration/customer_i18n_test.rb:26
```

## 0.39.1

Customer help-thread replies stay on the customer's thread.

### Host app

1. Bump `recording_studio_support` to `0.39.1`.
2. No Support migration. Re-pin the gem. No other host step.
3. An HTML reply on `/help/messages/:id` returns to that thread. The composer no longer sends the staff inbox path.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_inbox_test.rb:64
```

## 0.39.0

The oldest-open-ticket admin widget shows age in days.

### Host app

1. Bump `recording_studio_support` to `0.39.0`.
2. No Support migration. Re-pin the gem. No other host step.
3. The hub card value is days (`unit_label` `"days"`), `0` when no tickets are open. It no longer shows strings such as `5d 3h`. The operations metric stays seconds.

### Verify

```bash
bundle exec ruby -Itest test/admin_test.rb
cd test/dummy && bundle exec rails test test/models/support_ticket_reads_test.rb
```

## 0.38.15

Operations MCP `update_support_section` asks for the section recording id once.

### Host app

1. Bump `recording_studio_support` to `0.38.15`.
2. No Support migration. Re-pin the gem. No other host step.
3. The operations MCP/API description for `update_support_section` says what a SupportSection is, that this tool updates it, and to pass the section recording id once. Title and icon still go at the root. It does not repeat the shared type blurb or the create `parent_id` guidance. Tool names and behavior are unchanged.

### Verify

```bash
bundle exec rake test TEST=test/mcp_copy_test.rb
```

## 0.38.14

Public help articles load, and unknown section icons are rejected on save.

### Host app

1. Bump `recording_studio_support` to `0.38.14`.
2. No Support migration. Re-pin the gem. No other host step.
3. Public article URLs under `/help/:uuid/:slug` now link back to the section. Hosts that already installed `as: :public_help` and `as: :public_help_section` need no route change.
4. `icon` on sections and pages must be a name FlatPack already exposes (or blank). An unknown name such as `book` is `invalid_input`. Existing bad icons still 500 on `/help` until revised.
5. Operations MCP `destroy_support_page` description no longer mentions an ops API client. Tool names and behavior are unchanged.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/public_support_pages_test.rb test/integration/support_api_test.rb test/models/support_icon_test.rb
```

## 0.38.13

Operations MCP names `destroy_support_page` for the existing operations page trash.

### Host app

1. Bump `recording_studio_support` to `0.38.13`.
2. No Support migration. Re-pin the gem. No other host step.
3. Operations MCP `include_tools(*RecordingStudioSupport::McpCopy.tool_names(api: :operations))` now includes `destroy_support_page`. That tool calls operations `DELETE …/support_pages/:id` (`Access.authorize_edit!` then `Pages.trash!`). It is not on the public server.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_api_test.rb
```

## 0.38.12

Delegated OAuth on Recording Studio API 1.23.0 or later: a `:view` token cannot write help even when the person has `:edit`. Top-level help create was the hole (HandlerGuard skips `:create`). App-only tokens were already refused.

### Host app

1. Bump `recording_studio_support` to `0.38.12`.
2. No Support migration. Re-pin the gem. No other host step.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_api_test.rb
```

## 0.38.11

An unknown ticket `priority` on open or update is `invalid_input`.

### Host app

1. Bump `recording_studio_support` to `0.38.11`.
2. No Support migration. Re-pin the gem. No other host step.
3. `open_support_ticket` and `update_support_ticket` (and the matching HTTP routes) reject a value that is not in `SupportTicket::PRIORITIES`. The message is `priority must be` plus that list joined with `or`. Close does not take `priority`.
4. Operations `GET …/support_tickets/:id` accepts a SupportTicket id or a recording id (`Tickets.find!`). PATCH, close, and ticket-message routes still take a recording id (`owns_scoping` is read-only in Recording Studio API).

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_tickets_api_test.rb
```

## 0.38.10

Customer replies reopen resolved tickets under a host write policy. View-only staff can list and read tickets. Customers see published noindex help. Operations MCP tool_names includes Support metrics.

### Host app

1. Bump `recording_studio_support` to `0.38.10`.
2. No Support migration. Re-pin the gem. No other host step.
3. A requester reply still uses `reply_to_support_ticket` / the web Messages composer. The reopen write is a support-team person with Accessible `:edit` on the ticket, never an ApiClient. The `updated` event `actor` is that person, `impersonator` is the customer who replied, and `metadata` keeps `changes` plus Messages `message_id` and `message_group_id`. If no such person exists, the ticket stays resolved and Rails logs a warning. A host `authorize_write` that refuses the customer on the ticket recording still reopens it.
4. Operations AdminRoot `:view` can list and show tickets and list ticket messages. Writes stay at SupportCenter `:edit`.
5. Customer help list/show/search uses published pages (including noindex) plus Views `tracking_access_action`. Search Instant engine hits still use `indexable`.
6. Operations MCP `include_tools(*RecordingStudioSupport::McpCopy.tool_names(api: :operations))` now includes Support metric names. Drop any host copy of those names. Catalog metrics stay off `register_tool`.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_ticket_messages_api_test.rb test/integration/support_tickets_api_test.rb test/integration/support_api_test.rb test/models/support_ticket_events_test.rb test/models/support_pages_domain_test.rb
bundle exec rake test TEST=test/mcp_copy_test.rb
```

## 0.38.9

Public open-ticket create passes `parent: :server` when the loaded API accepts that keyword. An older API keeps the 0.38.8 registration and still boots.

### Host app

1. Bump `recording_studio_support` to `0.38.9`. No Support migration. A host that keeps its current `recording_studio_api` has no other step. Open a ticket the same way as 0.38.8: `subject`, `body`, and optional `priority` (`low`, `normal`, or `high`). Leave `parent_id` blank. The MCP open description still says so.
2. Only if you upgrade `recording_studio_api` to 1.22.0 (`>= 1.22.0`, `< 2.0`): that gem requires Recording Studio `>= 7.7.0` and Accessible `>= 0.50.0`, and Admin `>= 2.19.0` when Admin is loaded. Add `config/recording_studio_api.yml`. API 1.22 calls `config_for` and Rails raises when the file is missing. Run `bin/rails generate recording_studio_api:migrations` and migrate. That migration adds nullable `owner_type` and `owner_id` on `recording_studio_api_api_clients`. Bump Notifications to `>= 0.19.5` and Users to `>= 0.33.0` when those gems register a non-GET endpoint with `scope_id: false` and no `required_role`. Dummy pins `v0.19.5` and `v0.33.0`. With that API, the create docs and the MCP input omit `parent_id`, and a sent `parent_id` is ignored. Support files the ticket under the current SupportCenter. The conversation stays on that centre's `:support` mount.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_tickets_api_test.rb
bundle exec rake test TEST=test/mcp_copy_test.rb
```

## 0.38.8

`open_support_ticket` input lists `subject`, `body`, and `priority`. Operations MCP can close a ticket.

### Host app

1. Bump `recording_studio_support` to `0.38.8`.
2. No Support migration. Re-pin the gem. No other host step.
3. `priority` on open is `low`, `normal`, or `high`, from `SupportTicket::PRIORITIES`. Leave `parent_id` blank. MCP 0.45.2 still shows that field for a non-root create. Support files the ticket under the support centre.
4. Operations tool `close_support_ticket` resolves a ticket. It is not on the public server. A requester reply still reopens a resolved ticket.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_tickets_api_test.rb
bundle exec rake test TEST=test/mcp_copy_test.rb
```

## 0.38.7

Public ticket reply and mark-read declare `required_role: :view` so Recording Studio API 1.21.7 can boot.

### Host app

1. Bump `recording_studio_support` to `0.38.7`.
2. No Support migration.
3. Who can reply or mark a ticket read is unchanged. Public still needs `:view` on the grant scope, then the ticket stays on that actor's list, then Accessible on the conversation. Operations still needs SupportCenter `:edit`.
4. GET `support_ticket_messages/:id` does not need `required_role`. API 1.21.7 exempts GET. `GET support_ticket_unread_count` does not set `scope_id: false`.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_ticket_messages_api_test.rb
```

## 0.38.6

Named MCP tools for Support. Ticket message API keyed by the ticket recording id.

### Host app

1. Bump `recording_studio_support` to `0.38.6`.
2. No Support migration.
3. Ticket routes for list, show, open, and update are unchanged. New routes: `GET …/support_ticket_messages/:id`, `POST …/support_ticket_reply/:id`, `POST …/support_ticket_mark_read/:id`, and `GET …/support_ticket_unread_count` on public and operations.
4. Public ticket OpenAPI stays in the group Support Ticket. Message tools sit in Support Messages.
5. Hosts that load Recording Studio MCP `~> 0.45.2` include `RecordingStudioSupport::McpCopy.tool_names(api: :public)` and `api: :operations`. Support does not gemspec-depend on MCP.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_ticket_messages_api_test.rb test/integration/support_operation_docs_test.rb test/integration/support_tickets_api_test.rb
bundle exec rake test TEST=test/mcp_copy_test.rb
```

## 0.38.5

Help icons are inline SVG from FlatPack 0.2.0. The admin icon field asks the server for a new preview when the name changes.

### Host app

1. Bump `recording_studio_support` to `0.38.5`.
2. Pin `flat_pack` to `>= 0.2.0`, `< 1.0` (dummy tag `v0.2.0`). The gemspec floor moved up from `0.1.376` because this release renders icon paths on the server. FlatPack 0.1 leaves an empty SVG, and `flat-pack--icon` is gone.
3. No Support migration. Staff permission, Accessible checks, and draft privacy stay as they are.
4. If `config/importmap.rb` pins `flat_pack/heroicons` or `heroicons.js`, delete that pin. Support does not import it.
5. Keep the Support Stimulus pin and `eagerLoadControllersFrom("controllers/recording_studio_support", application)`. The icon preview controller still loads from that directory. It sets the Turbo Frame `src` to `GET /admin/support/icon_preview`. That request uses the same `:edit` check as the section and page forms.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/admin_support_section_test.rb test/integration/public_support_pages_test.rb
```

## 0.38.4

Public page list, show, and search share one docs tag. Public tickets have their own group. Ticket routes are unchanged.

### Host app

1. Bump `recording_studio_support` to `0.38.4`.
2. No Support migration.
3. Public `GET` and `POST /recording_studio_api/api/v1/support_tickets` still open, list, and show the signed-in actor's tickets. A missing token is `401`. Someone else's ticket is `404`.
4. Public page list, show, and search share the tag Support Page, in the group Support. Public tickets use the tag and group Support Ticket. Operations pages, sections, centers, and tickets stay in Support. Trash actions stay in Support Trash.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_operation_docs_test.rb test/integration/support_tickets_api_test.rb test/integration/support_api_test.rb
```

## 0.38.3

Public Support lists, shows, and searches published pages. Publish, unpublish, move, and trash stay on the operations API.

### Host app

1. Bump `recording_studio_support` to `0.38.3`.
2. No Support migration.
3. Public OpenAPI and MCP no longer list publish, unpublish, update publishing, move, or the trash actions on SupportPage. A missing token stays `401`. A signed-in public token receives `404` or `422`. Those calls were already unsuccessful.
4. Published-page search is `GET /recording_studio_api/api/v1/support_page_search?q=`. The MCP tool title is Search support pages.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_operation_docs_test.rb test/integration/support_api_test.rb
```

## 0.38.2

Support Stimulus controllers are pinned with `preload: false`. The import map does not emit `modulepreload` links for them. `eagerLoadControllersFrom("controllers/recording_studio_support", application)` still imports them, including icon preview on section and page forms.

### Host app

1. Bump `recording_studio_support` to `0.38.2`.
2. No Support migration.
3. If `config/importmap.rb` pins `controllers/recording_studio_support`, add `preload: false` to that `pin_all_from`. Leave the `eagerLoadControllersFrom` call as it is.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_importmap_test.rb
```

## 0.38.1

OpenAPI and MCP docs for Support operations use action-first titles. Pages, sections, centers, and tickets stay in the group Support. Trash actions use the group Support Trash.

### Host app

1. Bump `recording_studio_support` to `0.38.1`.
2. No Support migration. Routes, Accessible checks, staff permission, and draft privacy stay as they are.
3. Docs titles change. Publish support page and Unpublish support page are the per-type titles MCP 0.36.4 reads. Trash actions set `tag_suffix` to `Trash`, so their sidebar group is Support Trash.
4. Require `recording_studio_mcp` `~> 0.36.4` once that version is tagged. Do not pin the unreleased branch. MCP 0.36.4 also requires Recording Studio API `>= 1.6.0`.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_operation_docs_test.rb
```

## 0.38.0

Recording Studio dependency caps in the Support gemspec widen. The floor of each one stays on the last tested minor (`X.Y.0`). Dummy and development GitHub tags do not move.

### Host app

1. Bump `recording_studio_support` to `0.38.0`.
2. Gemspec ranges are now `recording_studio` `>= 7.0.0`, `< 8.0`; Admin `>= 2.16.0`, `< 3.0`; Moveable `>= 5.0.0`, `< 7.0`; Publishable `>= 0.18.0`, `< 2.0`; Trashable `>= 0.17.0`, `< 2.0`; Notifications Email `>= 0.5.4`, `< 2.0`. Every other `recording_studio_*` dependency keeps its current floor and caps at `< 2.0`.
3. No Support migration. Keep the dummy-tested tags until you choose a newer release.

### Verify

```bash
bundle exec ruby -Itest test/recording_studio_support_test.rb test/metrics_test.rb test/trashable_sibling_api_test.rb
```

## 0.37.0

Recording Studio API 0.26 resolves each route id through the token scope and runs `authorize!` before the handler. There is no write opt-out.

### Host app

1. Bump `recording_studio_support` to `0.37.0`.
2. Require `recording_studio_api` `>= 0.26.0`, `< 1.0` (tag `v0.26.0`). Attachable 0.28 and Publishable 0.18.1 already allow that range.
3. Provision operations clients on the admin root. Help pages, sections, and tickets live under that root's support centre.
4. A workspace-scoped token can read a published page in the current support centre and a ticket on that actor's own list. It cannot update, move, publish, or destroy those records. Those route ids are `404`.
5. No Support migration. Public page show and public ticket show keep Support's own filters (`owns_scoping: true`).
6. Notifications, Messages, and Users still register paths that capture `:id` without `recordable_type` or `scope_id: false`. API 0.26 will not boot the host until each of those endpoints declares one. The dummy passes `scope_id: false` for those names in `test/dummy/config/initializers/recording_studio_api_sibling_scope.rb`. Copy that declaration, or bump those gems when they ship it.

### Verify

```bash
cd test/dummy && bundle exec rails test test/integration/support_api_test.rb test/integration/support_tickets_api_test.rb
```

## 0.36.0

Recording Studio Support requires Recording Studio 7. `root_recording_for` only finds a root. Create one with `create_root_recording!(recordable, actor:)`.

### Host app

1. Bump `recording_studio_support` to `0.36.0`.
2. Require Recording Studio `>= 7.0`, `< 8.0` (tag `v7.0.0`), Messages `>= 0.30.0`, `< 1.0` (tag `v0.30.0`), Moveable `>= 5.0`, `< 6.0` (tag `v5.0.0`), Accessible `>= 0.44.0`, `< 1.0` (tag `v0.44.0`), Admin `>= 2.16.0`, `< 3.0` (tag `v2.16.0`), Trashable `>= 0.17.0`, `< 1.0` (tag `v0.17.0`), and Search `>= 0.14.0`, `< 1.0` (tag `v0.14.0`).
3. Set `config.authorize_write`. Do not set `allow_unauthorized_writes`.
4. Copy core migration `20261114090000_add_root_recording_id_to_recording_studio_events` when `recording_studio_events` has no `root_recording_id`, then migrate.
5. Use `access_recording_resolver`. Admin 2.16 dropped `site_admin_recording_resolver`.
6. No Support migration. Kept reads stay on `Recording.kept` and `RecordingStudio.kept_sql`. Staff still reach a ticket message group only through an inherited grant and are not seated on the group. The ticket creator still gets `:edit` on that one group.
7. Users 0.30 rejects passwords shorter than 12 unless the host sets `minimum_password_length`. Dummy sets it to 8. Pass the new user as `actor:` when recording their profile. The People root write needs an actor.
8. Search calls need `actor:` and `root:`, or `unscoped: true`. Support passes `unscoped: true` after it has already limited the rows. Call `instant_search_field` from the view. It is not a method on the Search routes.
9. Set Accessible `admin_root_resolver` to the admin root recording. Support's admin section is site-wide, and Admin allows that only when this resolver returns the current access recording.

### Verify

```bash
bundle exec ruby -Itest test/recording_studio_support_test.rb test/recording_studio_declarations_test.rb test/metrics_access_test.rb test/trashable_sibling_api_test.rb
cd test/dummy && bundle exec rails test test/models/support_ticket_reads_test.rb test/integration/support_pages_ui_test.rb
```

## 0.35.3

The gemspec allows Recording Studio `>= 6.14.0, < 8.0`. Development and the dummy stay on `v6.14.0`.

### Host app

1. Bump `recording_studio_support` to `0.35.3`.
2. No migration. A host may resolve Recording Studio 7. This release does not change the tested pin.

### Verify

```bash
bundle exec ruby -Itest test/recording_studio_support_test.rb test/trashable_sibling_api_test.rb
```

## 0.35.2

A resolved ticket still reopens when a customer creates a message. Support registers that on Recording Studio `after_record` once at load.

### Host app

1. Bump `recording_studio_support` to `0.35.2`.
2. Drop any call to `RecordingStudioSupport::Messages::SendMessageReopen.install!`. That module is gone.
3. No migration. The reopen runs inside the message transaction, so a failed reopen rolls the message back.

### Verify

```bash
bundle exec ruby -Itest test/reopen_on_customer_message_test.rb test/messages_inbox_test.rb
cd test/dummy && bundle exec rails test test/models/support_ticket_events_test.rb
```

## 0.35.1

Search engine Instant keeps Search's own hits, then drops draft support pages. Other models in that result stay.

### Host app

1. Bump `recording_studio_support` to `0.35.1`.
2. No migration. Search that requires a root for Instant hits returns those hits again. Draft support pages stay out of the engine Instant results.

### Verify

```bash
bundle exec ruby -Itest test/instant_pages_test.rb test/recording_studio_support_test.rb test/trashable_sibling_api_test.rb
cd test/dummy && bundle exec rails test test/integration/support_instant_search_test.rb
```

## 0.35.0

Kept reads use `RecordingStudio::Recording.kept` and `RecordingStudio.kept_sql`. Support does not call Trashable's kept/active/trashed SQL helpers and does not add its own `trashed_at` predicate.

### Host app

1. Bump `recording_studio_support` to `0.35.0`.
2. Require Recording Studio `>= 6.14.0` (tag `v6.14.0`), Accessible `>= 0.42.0` (tag `v0.42.0`), and Trashable `>= 0.16.0` (tag `v0.16.0`).
3. Copy core migration `20261114090000_add_root_recording_id_to_recording_studio_events` when `recording_studio_events` has no `root_recording_id`, then migrate.
4. Trashable `0.16` registers `:trashable`, so `Recording.kept` hides trashed rows. It removes `recording_studio_trashable_kept_sql`, `recording_studio_trashable_active`, `recording_studio_trashable_including_trashed`, and `recording_studio_trashable_trashed_sql`. Set `config.access_management_actor_scope` before manage access.
5. No Support migration. Trash and restore stay on `recording_studio_trashable_trash!` / `recording_studio_trashable_restore!`. Recording Studio API `v0.23.1` still calls the removed helper. Point that call at `RecordingStudio.kept_sql` until API drops it.

### Verify

```bash
bundle exec ruby -Itest test/trashable_sibling_api_test.rb test/support_section_slug_test.rb test/support_ticket_test.rb test/recording_studio_support_test.rb
cd test/dummy && bundle exec rails test test/models/trashable_sibling_parity_test.rb test/models/support_ticket_reads_test.rb
```

## 0.34.1

A customer reply notifies support admins who only inherit access. The sender is not notified.

### Host app

1. Bump `recording_studio_support` to `0.34.1`.
2. Pin `recording_studio_messages` `>= 0.26.0` (tag `v0.26.0`) and `recording_studio_accessible` `>= 0.33.0` (tag `v0.33.0`).
3. No migration. Staff still get no grant on the ticket message group.

### Verify

```bash
bundle exec ruby -Itest test/recording_studio_support_test.rb test/trashable_sibling_api_test.rb
cd test/dummy && bundle exec rails test test/integration/support_inbox_test.rb
```

## 0.34.0

Ticket conversations inherit access. The customer gets `:edit` on the message group. Staff are not seated on it.

### Host app

1. Bump `recording_studio_support` to `0.34.0`.
2. Pin `recording_studio_messages` `>= 0.22.0`. `access: :inherited` is not in older Messages. Dummy stays on tag `v0.25.1`.
3. Leave ticket message groups without staff grants. Staff view and reply through `:edit` inherited from SupportCenter or AdminRoot.
4. A support-team person's My tickets list is tickets they created. A direct ticket URL still opens when they have `:view` on the group.
5. Staff notifications for a new ticket wait on the Messages change for inherited recipients. This gem does not seat staff to restore them.

### Verify

```bash
bundle exec ruby -Itest test/messages_inbox_test.rb
bundle exec rails test test/dummy/test/models/support_ticket_test.rb test/dummy/test/integration/support_membership_lock_test.rb test/dummy/test/integration/support_inbox_test.rb test/dummy/test/integration/support_center_tree_test.rb
```

## 0.32.2

Wrong-parent SupportPage create is `invalid_input`. Section, page, and SupportCenter writes pass `actor:`.

### Host app

1. Bump `recording_studio_support` to `0.32.2`.

### Verify

```bash
bundle exec rake test
bundle exec rubocop
```

## 0.32.1

API and MCP docs group Support pages, sections, and centers under Support. No host code change.

### Host app

1. Bump `recording_studio_support` to `0.32.1`.

### Verify

```bash
bundle exec rake test
bundle exec rubocop
```

## 0.32.0

SupportCenter is on the staff (`:operations`) API. Wrong parents are a 4xx `parent_id` error, not an internal error.

### Host app

1. Bump `recording_studio_support` to `0.32.0`.
2. On a fresh database, create the center with operations `POST …/support_centers` and `parent_id` of the AdminRoot recording, or keep recording it in setup.

### Verify

```bash
bundle exec rake test
bundle exec rubocop
```

## 0.31.0

Support-team public names now say support inbox or support ticket. There are no aliases. Follow CHANGELOG 0.31.0 for the old-to-new map.

### Host app

1. Bump `recording_studio_support` to `0.31.0`.
2. Point the support mount at `support_inbox` and `support_tickets` if the host named the old controllers.
3. Call `RecordingStudioSupport.support_team_permission` from Trashable and Moveable host hooks.
4. Update Instant audience to `:support_team`.

### Verify

```bash
bundle exec rake test
bundle exec rubocop
```

## 0.30.0

Tickets have no person field. Status is open or resolved, in the conversation header as a default Button dropdown. A customer message on a resolved ticket reopens it.

### Host app

1. Bump `recording_studio_support` to `0.30.0`.
2. `bin/rails generate recording_studio_support:migrations`
3. `bin/rails db:migrate`

If the host already copied `*_create_recording_studio_support_tickets.rb`, replace that file with this gem's create_table and migrate a fresh table. Existing ticket rows are not kept. There is no backfill for assignee or for `waiting_on_customer` / `waiting_on_support`.

### Verify

```bash
bundle exec rake test
bundle exec rubocop
```

## 0.29.0

Support ticket status lives in the conversation header. Messages must be 0.17.0 or newer.

### Host app

1. Bump `recording_studio_support` to `0.29.0`.
2. Pin `recording_studio_messages` `>= 0.17.0` (tag `v0.17.0`).
3. `bin/rails generate recording_studio_messages:migrations`
4. `bin/rails db:migrate`

Messages 0.15 added `recording_studio_message_reads`. Skip step 3 if that table is already there. Support has no new tables.

Do not keep a host copy of the old form above the support inbox. Support renders Status through Messages `messages_panel_right_header` and `messages_panel_right_header_mobile`. Hosts that already defined those helpers should call `super` or drop their copy.

### Verify

```bash
bundle exec rake test
bundle exec rubocop
```

## 0.28.0

Tickets and help sections live under a host-created `SupportCenter`. Ticket threads are tagged MessageGroups. There is no data migration.

### Host app

1. Bump `recording_studio_support` to `0.28.0`.
2. Pin `recording_studio_messages` `>= 0.12.0` (tag `v0.14.0`) and `recording_studio_accessible` `~> 0.24` (tag `v0.24.1`). Dummy Flatpack is `v0.1.341`.
3. Set `config.parent_root_type` before models load if the parent is not `AdminRoot`.
4. Add `"RecordingStudioSupport::SupportCenter"` to `config.recordable_types`.
5. Record the center during setup. Example: `admin_root.record(RecordingStudioSupport::SupportCenter)`. Look up with `RecordingStudioSupport::SupportCenters.current` / `for_parent`.
6. Remove `Messages.to(keys: [:support], …)` from Workspace. SupportCenter already enables the `:support` mount.
7. Remove `config.messages_admin_email` and `config.messages_admin_finder`. Support team is Accessible `:edit` on the SupportCenter or its admin root.
8. `bin/rails generate recording_studio_support:migrations`
9. `bin/rails db:migrate`

If the host already copied `*_create_recording_studio_support_tickets.rb` with `message_group_id`, replace that file with this gem's create_table (no `message_group_id`) and migrate a fresh table. Existing ticket rows are not kept. There is no backfill. The 0.27 drop-column migration is gone from the generator.

### Verify

```bash
bundle exec rake test
bundle exec rubocop
```

## 0.27.0

`SupportTicket` is a recordable child of a MessageGroup recording. This release deletes existing ticket rows and drops `message_group_id`. Tickets are not in use, so there is no backfill.

### Host app

1. Bump `recording_studio_support` to `0.27.0`.
2. Add `"RecordingStudioSupport::SupportTicket"` to `config.recordable_types`.
3. `bin/rails generate recording_studio_support:migrations`
4. `bin/rails db:migrate`

The generated migration deletes every `recording_studio_support_tickets` row, then drops `message_group_id` and `index_rs_support_tickets_on_message_group_id`.

Host apps that already copied `20260925030000_create_recording_studio_support_tickets` into `db/migrate` (`*_create_recording_studio_support_tickets.rb`) should leave that file. Generate and run this release's migration on top of it. Existing ticket rows are deleted. There is no backfill.

### Verify

```bash
bundle exec rake test
bundle exec rubocop
```

## 0.26.0

Support follows Recording Studio `v6.1.0` layouts. There is no Support database migration.

`RecordingStudioSupport.configuration.layout` is the gem tier. `nil` uses `RecordingStudio.configuration.layout`, then `"recording_studio/default_layout"`. `false` skips the layout. A String names a layout. A callable is `->(controller:) { ... }` and returns a String, `nil`, or `false`.

### Host app

1. Bump `recording_studio_support` to `0.26.0`.
2. Pin `recording_studio` `>= 6.1.0` (tag `v6.1.0`), `flat_pack` `>= 0.1.315` (`0.1.329` (`3e49ad38b1980add449194d27265edaa7b892c0d`)), and `view_component` `4.19.0`.
3. Pin `recording_studio_messages` `v0.9.0`, `recording_studio_publishable` `v0.12.0`, `recording_studio_orderable` `v0.4.0`, `recording_studio_moveable` `v3.4.3`, `recording_studio_trashable` `v0.12.0`, `recording_studio_accessible` `v0.19.1`, `recording_studio_attachable` `v0.15.0`, `recording_studio_notifications` `v0.7.0`, `recording_studio_admin` `v2.7.0`, and `recording_studio_root_switchable` `v0.10.0` when the host mounts those gems. Orderable `v0.4.0`, Trashable `v0.12.0`, and Moveable `v3.4.3` drop `RecordingStudio::UsesDefaultLayout`. Earlier tags raise `NameError` when CI eager-loads controllers. Do not move Accessible to `0.20` or later until Messages grants the first group owner with `bootstrap_owner_access!`. Do not move Attachable to `0.22` or Notifications to `0.13` without the schema those releases add.
4. If Attachable, Logs, Metrics, Moveable, Notifications, Search, Views, Cache, Users, Root Switchable, Internationalization, or API still require `recording_studio` below 5, widen that requirement while Bundler loads the gemspec. Copy `test/support/widen_recording_studio_requirement.rb`. Do not ship that file in the host gem.
5. `bundle install`.
6. Remove `include RecordingStudio::UsesDefaultLayout` and any `layout "recording_studio/default_layout"` from controllers. Call `recording_studio_layout { RecordingStudioSupport.configuration.layout }` on the support base controller, or rely on that call in the engine controller.
7. Move page titles to `content_for :title` and `content_for :subtitle`. Delete inline `FlatPack::PageTitle` on those screens so the layout renders one `h1`.
8. Replace `recording_studio_page_nav` with `flat_pack_page_nav(round: true, style: :default, back_href:, back_tooltip:, anchor_href:, anchor_tooltip:)`.
9. Replace title-slot buttons with `register_page_nav`. Put custom controls in `recording_studio_page_nav_right`.
10. Remove `style:` and `theme:` from `FlatPack::Card`. Use `background:`, `border:`, and `shadow:`.
11. In a host layout that replaces the default, load `flat_pack/variables`, `flat_pack/application`, and `flat_pack/rich_text` before Tailwind. Draw back/close with `flat_pack_page_nav_tag` and actions with `page_nav_button_group`.

### Verify

```bash
bundle exec rake test
bundle exec rubocop
bundle exec rake recording_studio:check_layouts
```

## 0.25.0

Help page views move onto RecordingStudio_views (raw `ViewLog` rows on Logs). Support stops writing `recording_studio_support_page_views`. That table stays for this release. `PageView` is deprecated; drop it in a later release after hosts have backfilled.

Public Metrics key `support_page_views.over_time` is unchanged (unit `views`, `from`/`to`/`interval`, no `group_by`). Counts now come from Views raw logs for `RecordingStudioSupport::SupportPage`, still bucketed by `created_at`.

### Host app

1. Bump `recording_studio_support` to `0.25.0`.
2. Pin `recording_studio_views` `>= 0.8.0, < 0.9` (GitHub tag `v0.8.0`) and `recording_studio_logs` `>= 0.4.0, < 0.6` (tag `v0.5.0`).
3. `bundle install`.
4. `bin/rails generate recording_studio_logs:migrations`
5. `bin/rails generate recording_studio_views:install`
6. `bin/rails generate recording_studio_views:migrations`
7. `bin/rails db:migrate`
8. Mount Views:

```ruby
mount RecordingStudioViews::Engine, at: "/recording_studio_views"
```

9. In the shared layout **body** (not `<head>`), outside any Turbo permanent element:

```erb
<%= recording_studio_track_views %>
```

Views’ default resolver calls public `current_recording`. Support already exposes it. Public articles render on Publishable’s controller, which sets `@parent_recording` / `@recording`. Hosts must implement `current_recording` so those assigns count (a private helper_method is invisible to Views).

10. Pin the collector (importmap):

```ruby
pin "recording_studio_views/collector", to: "recording_studio_views/collector.js"
```

```js
import "recording_studio_views/collector"
```

11. Public help still needs to count logged-out visitors. Set the Accessible action Views uses:

```ruby
RecordingStudioAccessible.configure do |config|
  config.action_audiences[:"recording_studio_views.view"] = {
    allowed: %i[public signed_in granted],
    default: :public,
    granted_roles: %i[view edit admin],
    manage_role: :admin
  }
end

RecordingStudioViews.configure do |config|
  config.tracking_access_action = :"recording_studio_views.view"
end
```

12. Copy existing Support page-view rows (idempotent; skips ids already in Views):

```bash
bin/rails recording_studio_support:backfill_page_views
```

13. Schedule in the host (Views starts no cron):

- `RecordingStudioLogs::DailyAggregationJob`
- `RecordingStudioLogs::ReconciliationJob`
- `RecordingStudioLogs::RetentionCleanupJob`
- `RecordingStudioLogs::BackfillJob` after gaps
- `RecordingStudioViews::ReceiptCleanupJob`

14. Optional MaxMind GeoLite2 City: follow the Views README (`geoip_database_path`, credentials, `bin/rails recording_studio_views:geoip:update`). Geo stays off until that path is set.

15. Do **not** drop `recording_studio_support_page_views` in this release.

### Verify

```bash
bundle exec rake test
cd test/dummy && bundle exec rails test test/integration/admin_support_section_test.rb test/models/support_page_view_backfill_test.rb
```

## 0.24.0

No migration. Admin Support Help page views widget hides x-axis labels. Time to
close and Help page views screens add inline Date range and Group by filters
(`filter_presentation :inline`). Date range bounds the table; group by sets
day/week/month chart buckets. Admin stays `~> 2.0` (dummy tag `v2.3.0`).

### Host app

1. Bump `recording_studio_support` to `0.24.0`.
2. `bundle install`. No new Support migrations.

### Verify

```bash
bundle exec rake test
cd test/dummy && bundle exec rails test test/integration/admin_support_section_test.rb
```

## 0.23.2

No migration. Admin Support hub “Support pages” is a secondary link. Time to
close hides x-axis labels via Admin `chart_options`. Help page views maps
`{ date:, value: }` points (including Date x values) to `{ x:, y: }` strings.

### Host app

1. Bump `recording_studio_support` to `0.23.2`.
2. `bundle install`. No new Support migrations.

### Verify

```bash
bundle exec rake test
cd test/dummy && bundle exec rails test test/integration/admin_support_section_test.rb
```

## 0.23.1

No migration. Pin `recording_studio_metrics` `>= 0.5.0, < 0.6` (tag `v0.5.0`).
`chart_series` points are `{ x:, y: }` hashes so ApexCharts can plot Help page
views. Time to close already scaled to that shape.

### Host app

1. Bump `recording_studio_support` to `0.23.1`.
2. Pin `recording_studio_metrics` to tag `v0.5.0` (`>= 0.5.0, < 0.6`).
3. `bundle install`. No new Support migrations.

### Verify

```bash
bundle exec rake test
cd test/dummy && bundle exec rails test test/integration/admin_support_section_test.rb
```

## 0.23.0

No migration. Admin Support hub widgets read existing Metrics identifiers
(`support_tickets.unassigned_open`, `support_tickets.oldest_open_age`,
`support_tickets.avg_time_to_resolve`, `support_page_views.over_time`).
Unassigned tickets opens the Open tickets table filtered to Unassigned.
Oldest open opens that table (`status: open`, oldest first). Time to close
and Help page views open their own Admin screens (chart plus table). Tickets
stay under the Workspace. No new gems.

### Host app

1. Bump `recording_studio_support` to `0.23.0`.
2. `bundle install`. No new Support migrations.

### Verify

```bash
bundle exec rake test
cd test/dummy && bundle exec rails test test/integration/admin_support_section_test.rb
```

## 0.22.0

No migration. Operations `SupportPage` `operations:` stay
`index` / `show` / `create` / `update` / `destroy` so MCP `describe` matches
Admin writes. Public pages stay `index` / `show`. List handlers read API
`PaginateResourceCollection` `Page` as well as a Hash. Dummy still pins
API `v0.7.0`.

### Host app

1. Bump `recording_studio_support` to `0.22.0`.
2. `bundle install`. No new Support migrations.

### Verify

```bash
bundle exec rake test
cd test/dummy && bundle exec rails test test/integration/support_api_test.rb
```

## 0.21.0

No migration. Adds `support_page_views.over_time` over the existing
`recording_studio_support_page_views` table. Pin `recording_studio_metrics`
`>= 0.3.0, < 0.4`. The host still calls
`RecordingStudioMetrics::Api.register!(api: :operations)`.

## 0.20.0

No migration. Adds `support_tickets.avg_time_to_resolve`.

## 0.19.0

Section list search (`Sections.for_root` / `Sections.public_index` / Admin
section table filter) uses `SupportSection.search` (`recording_studio_search`
`pg_trgm` on title and slug). The hand-rolled `ILIKE` join is removed. Same
Search pin as before (`~> 0.6`, tag `v0.6.0`).

### Host app

1. Bump `recording_studio_support` to `0.19.0`.
2. `bundle install`.
3. Run `bin/rails generate recording_studio_support:migrations` and
   `bin/rails db:migrate` for `search_vector` + trigram indexes on
   `recording_studio_support_sections`.

### Verify

```bash
bundle exec rake test:all
cd test/dummy && bundle exec rails test test/models/support_sections_domain_test.rb
```

## 0.18.0

Adds `support_tickets.unassigned_open` and `support_tickets.oldest_open_age`
(seconds) to the operations metrics, and `group_by` on the ticket count and
time series metrics. Requires Recording Studio Metrics `~> 0.3`. No migration.

### Host app

1. Bump `recording_studio_support` to `0.18.0`.
2. Pin `recording_studio_metrics` to tag `v0.3.1` (`~> 0.3`).
3. `bundle install`.

## 0.17.0

Pin Trashable `v0.9.0` (`~> 0.9`). The section slug uniqueness join uses
`recording_studio_trashable_kept_sql`. Kept page/section AR filters keep main’s
additive `where(trashed_at: nil)` because `recording_studio_trashable_active`
unscopes `trashed_at` first and differs under a host default scope. No migration.
Trash and restore still use `recording_studio_trashable_trash!` /
`recording_studio_trashable_restore!`. Support does not call `void_recording!`.

### Host app

1. Bump `recording_studio_support` to `0.17.0`.
2. Pin `recording_studio_trashable` to tag `v0.9.0` (`~> 0.9`).
3. `bundle install`. No new Support or Trashable migrations for this bump.

### Verify

```bash
bundle exec rake test
cd test/dummy && bundle exec rails test test/models/trashable_sibling_parity_test.rb
```

## 0.15.0

Public page reads stay on the public API. Section reads and all Support writes move to operations. Handlers register through Recording Studio API `0.6.9` (PR `#30` until tagged).

### Host app

1. Bump `recording_studio_support` to `0.15.0`. Pin `recording_studio_api` to `v0.6.9` when tagged (dummy tracks API PR `#30` until then).
2. Move `GET support_sections` and nested `GET support_sections/:id/pages` to `/recording_studio_api/apis/operations/v1/…`.
3. Keep `GET support_pages` on the public API. Drop any host dependence on Support’s per-client search rate limit.

### Verify

```bash
bundle exec rake test:all
```

## 0.14.0

Support tickets. Each ticket owns a MessageGroup under `:support`. Membership on that mount is locked.

### Host app

1. Bump `recording_studio_support` to `0.14.0`. Messages stays on `~> 0.5` (dummy/development pin `v0.5.2`). `bundle install`.
2. Run `bin/rails generate recording_studio_support:migrations` and `bin/rails db:migrate` for `recording_studio_support_tickets`.
3. Point `/help/messages` at the customer ticket `index` / `new` / `create` / `show` (see installer routes). Contact still defaults to `/help/messages`.
4. Existing per-user MessageGroups are not migrated. New conversations open as tickets via `Tickets.open!`.
5. Enable Messages on Workspace with membership lock:

```ruby
include RecordingStudio::Capabilities::Messages.to(
  keys: [:support],
  membership_locked: [:support]
)
```

Trusted support-team grants use `RecordingStudioMessages.allow_membership_change` (Support’s `sync_support_team_grants!` already wraps this). Mount key stays `:support`.

### Verify

```bash
bundle exec rake test:all
```

## 0.13.0

Customer-facing Support copy lives under `recording_studio.support.*`. Kit pins: Messages `v0.5.2`, Notifications `v0.4.0`, Flatpack `v0.1.206`, Internationalization `v0.1.2` (host/dummy only), Users `v0.15.0` (host). Recording Studio stays `v4.2.2`. API is `v0.6.4`. Allows Notifications 0.4 (`>= 0.3.1`, `< 1`).

### Host app

1. Widen gemspec constraints: Messages `~> 0.5`. Notifications `>= 0.3.1`, `< 1` (allows 0.4). Dummy pins Messages `v0.5.2` and Notifications `v0.4.0`. Do not add `RecordingStudio_Internationalization` to this gem. `bundle install`.
2. English screens stay the same. To offer another language, copy `recording_studio.support.*` from `config/locales/en.yml` into the host and list that locale in `config.i18n.available_locales`. Dummy `test/dummy/config/locales/fr.yml` is a complete starting point.
3. Config and helper copy (`public_help_title`, `public_contact_label`, Search `placeholder:`) still override the locale when you set custom text.
4. Pin Flatpack `v0.1.206` if you want kit chrome (PageNav, Search, chat) to follow the locale too.

### Verify

```bash
bundle exec rake test:all
```

## 0.9.7

Admin Support hub title defaults to Support. Optional JSON API for sections and pages.

### Host app

1. No Support migrations. JSON API needs the host to add `recording_studio_api` `v0.5.5`, run its install/migrations, and mount `/recording_studio_api`.
2. Default `admin_help_title` is **Support**. Change your initializer if you still set `"Help"` and want the new words.
3. Enable `:api_access_point` on roots that hold API keys (`Workspace` and `AdminRoot` in dummy). Writes need AdminRoot `:edit`. `GET /recording_studio_api/api/v1/support_pages?q=` searches articles via `SupportPage.search`. Default search rate limit is 30 per client per minute. Endpoint list: `docs/api.md`.

### Verify

```bash
bundle exec rake test:all
```

## 0.9.6

Public help index and article show layout polish. Dummy PageNav no longer injects Sign out or Root Switchable. Public article body uses `FlatPack::Content::Component` (18px reading type).

### Host app

1. No migrations or route changes.
2. Pin Flatpack to `adc3c6ed9ea6` (Content + 18px; Flatpack #215). No `v0.1.185` tag yet.
3. If you overrode `public_pages/index` or `public_pages/show`, adopt the centered larger title, prominent Search, 3-column section cards, date subtitle, figure-wrapped images, and `FlatPack::Content::Component` around the long-form body (or keep your override intentionally).
4. Dummy hosts that copied Sign out / Root Switchable into `recording_studio/_default_layout_head.html.erb` can drop that chrome.

### Verify

```bash
bundle exec rake test:all
```

## 0.9.5

Article search moves from `ILIKE` to Recording Studio Search trigram (`pg_trgm`) on `SupportPage` only. Sections stay as they are. No AI / pgvector. Section page search types into Instant UI (same trigram).

### Host app

1. Add the Search gem (GitHub tag `v0.6.0`; English I18n keys under
   `recording_studio.search`, no host migration for English):

```ruby
gem "recording_studio_search", "~> 0.6",
    github: "bowerbird-app/RecordingStudio_search", tag: "v0.6.0"
```

2. `bundle install`
3. `bin/rails generate recording_studio_search:install` then `bin/rails db:migrate` (query-cache table only; does not enable `vector`)
4. Confirm the Search initializer keeps `config.default_backend = :pg_trgm` and allowlists only `RecordingStudioSupport::SupportPage` for Instant
5. Mount `RecordingStudioSearch::Engine` at `/recording_studio_search`, pin Instant Stimulus, and add `/help/sections/:slug/instant_search`
6. `bin/rails generate recording_studio_support:migrations` and `bin/rails db:migrate` (adds `search_vector` + trigram indexes on `recording_studio_support_pages`)
7. Do **not** run `recording_studio_search:searchable_pgvector` for Support pages in this phase
8. Search `v0.6.0` inherits the host `ApplicationController`. Public `/help` Instant stays on Support’s public Instant controller (auth skipped). No host migration for the English I18n keys under `recording_studio.search`.

### Verify

```bash
bundle exec rake test:all
```

Public section article search (`/help/sections/:slug?q=`), support team section page search, and Admin support pages `search=` should still find pages by title/body. `/help?q=` still filters **sections** by title.

## 0.9.4

Kit GitHub tags only. Product Support behavior is unchanged. Gemspec `~>` ranges stay the same.

### Host app

1. Bump host Gemfile tags to Recording Studio `v4.2.1`, Users `v0.11.0` (if you use Users), Root Switchable `v0.5.1`, Moveable `v3.0.1`, Orderable `v0.2.2`, Publishable `v0.2.1`, Trashable `v0.4.1`, and Icons `v0.1.1`. Leave Accessible `v0.9.1`, Admin `v2.0.2`, Attachable `v0.5.1`, and Flatpack `v0.1.177`.
2. `bundle install`. No Support schema or generator run.
3. Users 0.11.0 adds password-reset and confirmation screens. Dummy stays without `:confirmable`. Hosts that use confirmable should map Devise confirmations to `recording_studio_user/auth/confirmations` as that gem’s upgrade notes say.

### Verify

```bash
bundle exec rake test:all
```

## 0.9.3

Optional Heroicons `icon` on help pages (articles), defaulting from the parent section on support forms.

### Host app

1. Run `bin/rails generate recording_studio_support:migrations` and `bin/rails db:migrate`. Adds optional `icon` on `recording_studio_support_pages`.
2. Existing pages have `icon` nil until an editor saves one (or you re-seed). Blank icons stay blank.
3. Support team page new/edit keeps Title, Description, and Body up front. Section and Icon sit under collapsed **Advanced settings** after Body (opens if the icon field has errors). New pages start from the selected section’s icon; you can clear or override it. Changing Section updates the icon when it still matches the previous section default. Edit also prefills a blank page icon from the parent section (saving without clearing stores that default).
4. Stimulus controller is now `recording-studio-support--icon-preview` (was `section-icon-preview`). Same importmap pin and eager load as 0.9.2 — restart so the renamed file loads.

### Verify

```bash
bundle exec rake test:all
```

## 0.9.2

Optional Heroicons `icon` on help sections for the public `/help` list.

### Host app

1. Run `bin/rails generate recording_studio_support:migrations` and `bin/rails db:migrate`. Adds optional `icon` on `recording_studio_support_sections`.
2. Existing sections have `icon` nil until an editor saves one (or you re-seed). Blank icons skip the glyph on `/help`.
3. Support team paste a [Heroicons](https://heroicons.com/) short name (e.g. `credit-card`) on section new/edit. Flatpack `IconComponent` renders it — no extra Heroicons gem. The form shows a live preview beside the field.
4. Pin and eager-load Support Stimulus controllers for the icon preview:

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

### Verify

```bash
bundle exec rake test:all
```

## 0.9.1

Public article show header (Badge → Title → description → date), optional `description` field, PageNav Home, Flatpack ContentEditor content-surface body.

### Host app

1. Run `bin/rails generate recording_studio_support:migrations` and `bin/rails db:migrate`. Adds optional `description` on `recording_studio_support_pages`.
2. Existing pages have `description` nil until an editor saves one (or you re-seed). Title stays required.
3. Public `/help/:uuid/:slug` no longer lists Related pages. Meta description uses `description` when set, otherwise the body excerpt.
4. Article PageNav uses secondary Home to `/help` (icon `home`, tooltip `"Home"`) instead of Close. Back still goes to the section (or `/help` with no section).
5. If the host overrides `recording_studio/default_layout`, map `page_nav_secondary_anchor_*` into Flatpack `secondary_anchor_href` / `_icon` / `_tooltip` (same wiring as 0.8.4).
6. Tip `blockquote` copy in article bodies uses the same text color as the rest of the article. Body lists use Flatpack `List` markers without `List::Item` interactive padding so steps stay prose-tight.
7. Article bodies use Flatpack ContentEditor’s display surface (`flat-pack-content-editor-content` via `support_page_body_class`), not Tailwind `prose`. Public show adds `mt-8` above and `mb-8 pb-8` below the body. Do not mount ContentEditor on the public page. Hosts must load `flat_pack/content_editor` stylesheet (same pattern as Flatpack’s dummy: link it next to `flat_pack/rich_text`).

### Verify

```bash
bundle exec rake test:all
```

## 0.9.0

Support is an Admin surface. Public `/help` is unchanged.

### Host app

1. Remount the Support engine at `/admin/support` **before** `recording_studio_admin_for … at: "/admin"`. Keep Accessible at `/admin/access`.
2. Set `config.pages_path = "/admin/support"` so Admin New/Edit/Move URLs match.
3. Redirect `/support` and `/support/*` to `/admin` (or remove the old mount).
4. Grant Accessible on the **admin root**. Switch to that root before opening `/admin`. Workspace `:edit` is not enough for support forms.
5. Open support team work from Admin Support tables. Preview, Publish, trash, and the body editor stay on `/admin/support…`.
6. Public `/help` stays the visitor surface. Do not browse support team content anonymously.

### Verify

```bash
bundle exec rake test:all
```

## 0.8.4

Public help section show: no breadcrumb, PageNav Home secondary, interactive article cards.

### Host app

1. No migrations or route changes.
2. If you override `recording_studio/default_layout`, map these `content_for` keys into Flatpack PageNav:
   - `page_nav_secondary_anchor_url` → `secondary_anchor_href`
   - `page_nav_secondary_anchor_icon` → `secondary_anchor_icon`
   - `page_nav_secondary_anchor_tooltip` → `secondary_anchor_tooltip`
   - `page_nav_anchor_url` → `anchor_href` (Flatpack no longer uses `anchor_url`)
3. Public section show sets the secondary Home slot via `support_public_section_page_nav`. Support team `/support` and public `/help` homepage stay as in 0.8.2 / 0.8.3.
4. Public section article cards use `style: :interactive`, Grid `gap: :lg`, Body `padding: :lg`, and a white card background via Flatpack `theme: { background: "var(--color-white)" }`.
5. Public section Search passes `size: :lg` (shared partial still defaults to `:md` for the support team). Rebuild Tailwind after Flatpack `v0.1.177`.
6. If Cards with `hover: :strong` do not change on hover, add Flatpack’s hover tokens in your Tailwind **utilities** layer (dummy `app/assets/tailwind/application.css` has the snippet). Flatpack’s kit rules are in `@layer components`, so Tailwind utilities like `border-[var(--card-border-color)]` currently win.

### Verify

```bash
bundle exec rake test:all
```

## 0.8.3

Public `/help` section cards use a white Flatpack Card background.

### Host app

1. No migrations or route changes.
2. Public `/help` section Cards set `theme: { background: "#ffffff" }`. If you overrode `public_pages/index`, adopt that (or keep your override intentionally).

### Verify

```bash
bundle exec rake test:all
```

## 0.8.2

Public `/help` home uses a welcoming title, larger search, and interactive section cards.

### Host app

1. No migrations or route changes.
2. Default `public_help_title` is **Hi, how can we help?**. Update your initializer if you still set `"Help"` and want the new words. Breadcrumbs that use `support_public_help_title` inherit the string.
3. Public `/help` no longer renders `public_help_subtitle`. Support team `/support` still uses `help_subtitle`.
4. Public `/help` section rows are interactive clickable Cards (`hover: :strong`) with an **N article(s)** line. Support team `/support` still uses `link_list` + count Badge.
5. If you overrode `public_pages/index`, adopt the Card + Grid layout (or keep your override intentionally).
6. Bump Flatpack to `v0.1.177` (or at least `0.1.175+`) so Search accepts `size:`. Public `/help` uses `size: :lg`. Drop any temporary Search height/type class overrides. Section and the support team search stay default `:md`.

### Verify

```bash
bundle exec rake test:all
```

## 0.8.1

Public help section show uses snippet cards and an optional host contact slot.

### Host app

1. No migrations or route changes.
2. Public `/help/sections/:slug` no longer lists pages with a Published badge. Cards link to the public article URL.
3. To show a contact footer on public section pages, set `public_contact_href` (and optionally `public_contact_label`) in `RecordingStudioSupport.configure`. Leave href blank to hide the slot.
4. Optional: set `public_section_subtitle` to a string or `->(section) { … }` for the topic blurb under the section title. Default is `Find answers in {title}.`
5. Support team `/support/sections/...` is unchanged.

### Verify

```bash
bundle exec rake test:all
```

## 0.7.4

Support team/admin process flows docs. Support authorize uses the page/section workspace root (or AdminRoot).

### Host app

1. No migrations or route changes.
2. Accessible grants stay on the **workspace root** (and AdminRoot for the support team). Support no longer treats “`:edit` on the switched current root” as enough to mutate another workspace’s page or section by UUID. Unauthorized **edit** / **update** redirects to the show page. Other denied writes show a **No access** page (403).
3. Before adding Edit, trash, publish/unpublish, or restore UI, read `docs/process-flows.md`.

### Verify

```bash
bundle exec rake test:all
```

## 0.7.3

Public section URLs use a Support-owned slug. Support team Help hub can create pages and sections.

### Host app

1. Run `bin/rails generate recording_studio_support:migrations` and `bin/rails db:migrate`. Section titles backfill into `slug`.
2. Change the public section route to `/help/sections/:slug` (was `:id`). Keep it **before** mounting Publishable at `/`.
3. Support team `/support` and `/support/sections/:id` stay on recording UUIDs. No support team slug URLs. Those two screens are readable without signing in; write screens stay Accessible `:edit`.
4. Expect Accessible `:edit` users to see **New section** / **New page** on `/support`. Viewers and logged-out visitors do not.
5. Do not add FriendlyId. Page public URLs stay Publishable `/help/:uuid/:slug`.
6. Hosts can keep Devise `authenticate_user!` on ApplicationController. Support skips it for section index/show only.
7. Host layouts that load `flat_pack/rich_text` before Tailwind should declare `@layer theme, base, components, utilities` first so TipTap borders keep their width.
8. Support show puts Publish, a Live/Draft status button, and icon-only trash in one PageTitle row. There is no live alert banner.
9. Public articles list Related published pages from the same section when any exist.
10. Help/support search overrides Flatpack Search tokens for a white field (`--color-white`) with a visible border.
11. Public articles set `<title>` from the page title and meta description from plain body text (tags stripped, entities decoded).

### Verify

```bash
bundle install
BUNDLE_GEMFILE=test/dummy/Gemfile bundle install
bundle exec rake test:all
```

## 0.7.0

Help pages live in a section. The support team picks the section by moving the page.

- Recording Studio `~> 4.2` (dummy GitHub tag `v4.2.0`)
- Accessible `~> 0.6` (dummy GitHub tag `v0.6.1`)
- Admin `~> 2.0` (dummy GitHub tag `2.0.0`)
- Attachable `~> 0.4` (dummy GitHub tag `0.4.0`)
- Trashable `~> 0.4` (dummy GitHub tag `0.4.0`)
- Orderable `~> 0.2` (dummy GitHub tag `0.2.0`)
- Publishable `~> 0.2` (dummy GitHub tag `v0.2.0`)
- Moveable `~> 3.0` (dummy GitHub tag `3.0.0`)

### Host app

1. Register `"RecordingStudioSupport::SupportSection"` next to `"RecordingStudioSupport::SupportPage"`.
2. Run `bin/rails generate recording_studio_support:migrations` and `bin/rails db:migrate`.
3. Add Moveable 3.0 and mount it at `/recording_studio_moveable`.
4. Enable Moveable only on Support pages with `.to`. Parent rules stay on `allowed_parent_types`.
5. Enable Orderable and Trashable on SupportSection. Do not enable Attachable or Publishable on the section.
6. Point `/help` and `/help/sections/:id` at the Support public controllers **before** mounting Publishable at `/`. Publishable also claims `/help/:uuid/:slug`.
7. Create pages under a section (`Pages.create!(parent_recording: section, ...)`). Move them with `move_to!`.
8. Keep one Admin Support section. Open **Support pages** and **Support sections** tables from that hub. Drop See every page and Latest pages. The page-count widget is the total of kept pages. The sections table Count column is the kept-page total for that section (`1` / `2`).
9. Drop Attachable and Orderable from SupportPage. Pictures go in the body through the Flatpack editor upload. Allow `img` in `Body.sanitize`.
10. Support team and public section lists show published pages only, with a Published badge. Support team Help home counts published pages.

Do not add a `section_id` column, nested sections, a gallery on SupportPage, or a second Admin app. Trashing a section cascade-trashes its pages (Trashable subtree). Empty sections trash cleanly.

### Verify

```bash
bundle install
BUNDLE_GEMFILE=test/dummy/Gemfile bundle install
bundle exec rake test:all
```

## 0.6.0

Support team edit help pages from the Admin help-pages table.

### Host app

1. Keep the existing Admin Support section. The child screen at `/admin/screens/help_pages` is the table of every page (draft and live).
2. Open Edit and New from that table. Those buttons still hit the Support page controllers (`/support/new`, `/support/:id/edit`). Do not add a second mutation stack. Writes still go through `record` / `revise`.
3. Take Edit off owner preview. Workspace `/support` stays for reading and publish preview.
4. Keep Sign out and Root Switchable off Support and Admin Support screens. Access can stay on Admin.
5. The support team with Accessible access on the admin root can edit from the table even when the current root is Admin. New pages still belong under a workspace.

### Verify

```bash
bundle install
BUNDLE_GEMFILE=test/dummy/Gemfile bundle install
bundle exec rake test:all
```

## 0.6.0

Public help pages through Publishable 0.2.

- Recording Studio `~> 4.2` (dummy GitHub tag `v4.2.0`)
- Accessible `~> 0.6` (dummy GitHub tag `v0.6.1`)
- Admin `~> 2.0` (dummy GitHub tag `2.0.0`)
- Attachable `~> 0.4` (dummy GitHub tag `0.4.0`)
- Trashable `~> 0.4` (dummy GitHub tag `0.4.0`)
- Orderable `~> 0.2` (dummy GitHub tag `0.2.0`)
- Publishable `~> 0.2` (dummy GitHub tag `v0.2.0`)

### Host app

1. Add Publishable 0.2 next to Support. Follow the Publishable 0.2 README.
2. Run `bin/rails generate recording_studio_publishable:install` (mount at `/` and install migrations).
3. Register `"RecordingStudioPublishable::Publishable"` next to `"RecordingStudioSupport::SupportPage"`.
4. Enable Publishable only on Support pages with `.to`. Set `public_layout` to `recording_studio/default_layout` (Publishable's own default is a second shell).
5. Point `/help` at `RecordingStudioSupport::PublicPagesController.action(:index)`.
6. Use `SupportPage.indexable` for the public list. Support team still manage pages at `/support`.
7. Keep writes on `record` / `revise` and Publishable's Update helper. Do not insert Recording rows by hand.
8. Set help titles on `RecordingStudioSupport.configure` if you do not want the defaults. Support screens keep default-layout back/close only.
9. Public `/help?q=` searches indexable pages with the same Flatpack Search widget as the support team. Do not add Elasticsearch.

Do not enable Publishable on Folder or Page just because the gem is installed. Do not use `recording_studio_publishable/application`. Do not invent a Support-only public shell.

### Verify

```bash
bundle install
BUNDLE_GEMFILE=test/dummy/Gemfile bundle install
bundle exec rake test:all
```

## 0.5.0

Authenticated help screens and an Admin Support section.

- Recording Studio `~> 4.2` (dummy GitHub tag `v4.2.0`)
- Accessible `~> 0.6` (dummy GitHub tag `v0.6.1`)
- Admin `~> 2.0` (dummy GitHub tag `2.0.0`)
- Attachable `~> 0.4` (dummy GitHub tag `0.4.0`)
- Trashable `~> 0.4` (dummy GitHub tag `0.4.0`)
- Orderable `~> 0.2` (dummy GitHub tag `0.2.0`)

### Host app

1. Add Admin 2.0 next to Support. Follow the Admin 2.0 README, not 1.x.
2. Mount authenticated screens: `mount RecordingStudioSupport::Engine, at: "/support"`.
3. Run `bin/rails generate recording_studio_support:migrations` for the page-view log table.
4. Create an admin root, enable `section :support`, and mount `recording_studio_admin_for :admin, at: "/admin"`.
5. Grant Accessible access on the workspace root (`:view` to read, `:edit` to write) and `bootstrap_owner_access!` on the admin root.
6. Keep writes on `record` / `revise` / `log_event!` and mixin helpers. Page reads go to `RecordingStudioSupport::PageView`, not a new page type.

Do not add Publishable, public pages, or an API in this slice.

### Verify

```bash
bundle install
BUNDLE_GEMFILE=test/dummy/Gemfile bundle install
bundle exec rake test:all
```

## 0.4.0

Support pages can attach images, go to trash, and sort those images.

- Recording Studio `~> 4.2` (dummy GitHub tag `v4.2.0`)
- Accessible `~> 0.6` (dummy GitHub tag `v0.6.1`)
- Attachable `~> 0.4` (dummy GitHub tag `0.4.0`)
- Trashable `~> 0.4` (dummy GitHub tag `0.4.0`)
- Orderable `~> 0.2` (dummy GitHub tag `0.2.0`)

### Host app

1. Add the three mixin gems with real gemspec constraints. GitHub hosting is not a reason to omit them.
2. Pin dummy or host Gemfiles at Attachable `0.4.0`, Trashable `0.4.0`, and Orderable `0.2.0`.
3. Run each mixin gem's migrations generator. Install Active Storage if the host does not already have it.
4. Keep enablement on Support pages only:

```ruby
include RecordingStudio::Capabilities::Attachable.to(
  allowed_content_types: ["image/*"],
  enabled_attachment_kinds: %i[image]
)
include RecordingStudio::Capabilities::Trashable.to
include RecordingStudio::Capabilities::Orderable.to(
  allows: ["RecordingStudioAttachable::Attachment"]
)
```

5. Attach images with `recording.import_attachment(...)`. Trash and restore with `recording_studio_trashable_trash!` / `recording_studio_trashable_restore!`. Reorder image siblings with `recording_studio_orderable_reorder!` or `recording_studio_orderable_move!`.

Do not add a support image type, Publishable, admin, or API in this slice.

### Verify

```bash
bundle install
BUNDLE_GEMFILE=test/dummy/Gemfile bundle install
bundle exec rake test:all
```

## 0.3.0

This repo is now Recording Studio Support, not the addon starting point.

- Ruby 3.3 or newer
- Rails 8.1 or newer
- Recording Studio `~> 4.2` (dummy GitHub tag `v4.2.0`)
- Accessible `~> 0.6` (dummy GitHub tag `v0.6.1`)
- Root Switchable dummy tag `v0.5.0` when the dummy host uses it
- FlatPack dummy tag `v0.1.133`

### Host app

1. Change the gem name from the old addon starting point to `recording_studio_support`.
2. Add `recording_studio`, `~> 4.2` and `recording_studio_accessible`, `~> 0.6`.
3. Register `"RecordingStudioSupport::SupportPage"` with your workspace type.
4. Run `bin/rails generate recording_studio_support:migrations` and `bin/rails db:migrate`.
5. Create pages with `root.record(RecordingStudioSupport::SupportPage)` and change them with `revise`.

Do not add Publishable, Attachable, Trashable, Orderable, or API in this slice.

### Verify

```bash
bundle install
BUNDLE_GEMFILE=test/dummy/Gemfile bundle install
bundle exec rake test:all
```
