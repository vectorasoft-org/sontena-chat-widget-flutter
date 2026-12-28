## 0.6.5

* **A parcel row names its merchant on mobile too.** The row was titled from
  the room's stored name — the barcode alone — while the web widget joined the
  host's `contextTitleKeys` (`qr_code · sender_code`) and read
  `6B21294054 · HM12465`. Mobile now joins the same two context keys with the
  same separator, so one room reads alike on both surfaces and a desk can tell
  two same-named merchants apart. The host only sends `sender_code` beside a
  `qr_code`, so an order or payout room resolves nothing here and keeps its own
  Channel title (`{order.code} - {sender.name}`) exactly as before.
* **The conversation list reads darker.** The last-message line and the row's
  time were too faint to scan at a glance; each is now one step darker
  (`0xFF667085` → `0xFF475467`, `0xFF98A2B3` → `0xFF667085`), keeping the
  row's order of emphasis — name, then line, then time.

## 0.6.4

* **The sender's merchant code now shows above their messages.** The code line
  under a sender's name (built in 0.6.2) had been gated off while messages
  carried no usable code. The engine now projects the host's business code onto
  every message as `author_code` (from the sender's `user_props.code`), so the
  line is enabled and shows ONLY that real code — a merchant code — never the
  chat transport id (`merchant-55`). A sender the host seated with no code shows
  no code line at all.
* The shared-media roster no longer prints a code under each name. The only
  value available there is the chat id, not a real business code, so it is left
  off rather than shown — the merchant code rides on messages, not the roster.

## 0.6.3

* **A conversation row shows its last message** — the line underneath is now
  the room's last message where chat-service sends one, falling back to the
  subject's own context as before, so a room with nothing to quote (or an
  older service) keeps the line it always had rather than going blank. An
  internal staff note is never quoted: the service withholds it, so a
  staff-only line cannot surface in a customer's list.
* **The row's time is now the right one.** `lastAt` was filled from the unread
  summary's `channels`, which reports the newest UNREAD moment and omits rooms
  that are fully read — so a caught-up room showed the wrong time, or none.
  The summary's new `rooms` array is applied after it and wins, covering every
  room whether read or not.
* Known gap: a message you send YOURSELF is not reflected in the list until
  the next summary (the service tells the other members, not you). It corrects
  itself on reconnect or when the app returns to the foreground.

## 0.6.2

* **The sender's own code beside their name** — `author_code`, carried on each
  message and rendered as a muted code next to the author, so two merchants
  with the same or similar name can be told apart. Absent for anyone the host
  seated without a code, which is most ordinary chat users.

## 0.6.1

* Package name is now `sontena_chat` in the published repo. 0.6.0 was published
  under the old name and cannot be resolved; use 0.6.1.

## 0.6.0

* **In-room context card** — the standard `§2.2` contract, rendered as a strip
  under the app bar: `title` (required), `subtitle`, `status {label, tone}`,
  ordered `lines[] {label, value, kind, currency?}`, `deeplink`, `icon`,
  `updated_at`, `mode`. Mobile had no in-room card at all before; the same
  contract renders on the web widget, so one card reads alike on both surfaces.
  Read from `context_card` on the host's session, then the engine's
  `channel-details`, then any `channel-changed` pushed while the room is open.
* `ChatFormat` — the one money/date path, so no widget spells a format literal.
  A `money` value is accepted either as a raw number — grouped and given the
  decimals its `currency` code is written with (KHR, VND, JPY and friends are
  written whole), the symbol coming from that code, and **with no currency the
  amount printing bare** — or as a string the host has already formatted, which
  prints as written. Which to send is the host's call. An already-formatted
  string is never re-parsed, so it cannot collapse to `0.00` — the trap that
  bites only at values >= 1,000, which is how it ships unnoticed.
  `kind: date` -> `YYYY-MM-DD`, `kind: datetime` -> `YYYY-MM-DD HH:MM`; digits
  and dashes only, so neither changes shape with the language. Hosts override
  with `ChatFormat(money:, date:, dateTime:, symbols:, decimals:)`.
* Card modes: `snapshot` (default) and `minimal` (`title` + `deeplink` only,
  for a tenant whose subject data must not sit at rest in chat-service). Read
  from the card, else the channel's `card_mode`, else `snapshot`; enforced on
  parse AND at render, so a stale full snapshot stored before a kind was
  tightened cannot leak its detail. An unrecognised mode is treated as
  `minimal`, since mode is a sensitivity flag.
* Forward compatibility throughout: no card -> no strip; no `title` -> no card;
  unknown `kind` -> plain text; unknown `tone` -> neutral; unknown fields
  ignored; a valueless line or labelless status dropped. This package ships
  inside apps released on their own cadence, so an old build will meet newer
  engine data.
* `VSChatOptions.onDeeplink` — the card's `deeplink` is host-space, untrusted
  data. The package never interprets or follows it: with no handler the card
  draws no control at all.
* `VSChatOptions.cardIcon` — resolves the card's opaque `icon` token to
  artwork; unresolved, the card simply draws no icon.
* `ChatService.getChannelDetails()` returns the room's name and card in ONE
  round trip, where the name alone used to cost one. Ships with a default body,
  so no existing implementer breaks.
* **The default theme is now `ChatTheme.neutral()`** (slate `#475569`), not
  `ChatTheme.houExpress()`: the package ships no one else's brand.
  `houExpress()` is unchanged and still available to ask for by name, and
  `ChatTheme.red()` is the in-room picker's red accent under a name that
  carries no business. A stored theme value the picker does not offer now
  leaves the host's own theme standing instead of silently going red.
* Removed the dead `PackageChannelType {type: 'package', package_id}`.
* New strings: `cardOpen`, `cardUpdated` (en + km).

Everything above is additive to the host-facing API except the
`PackageChannelType` removal and the default-theme change; neither affects
`hou-merchant` or `hou-driver`, which pass a theme explicitly and never
referenced that type.

## 0.5.0

* Conversation-list filter redesign (twin of the web widget `vschat.js`,
  "Option A"): the horizontal pill strip is replaced by one **Channels**
  dropdown (All channels + every channel present, each with its room count)
  and, when anything is unread, a global **Unread · N** toggle keyed on the
  inbox total — so the bar scales to any number of channels and a scoped
  default never hides unread elsewhere.
* `VSChatOptions.defaultChannel`: the filter the list opens on, resolved ONCE
  per session, matched by topic code / `channel_type` (language-proof) or
  display name; the user's later choice then persists. Same option, same name
  as the web widget's `cfg.defaultChannel`. Apps leave it unset (all channels).
* Typography labels in the appearance picker (System / Rounded / Serif / Mono)
  are no longer transliterated into Khmer — they read cleaner left in Latin.
* New strings: `channels`, `allChannels` (en + km).

## 0.4.0

* Conversation list redesign (twin of the web widget `vschat.js`): one flat
  column sorted by last activity (newest first), replacing the collapsing
  topic groups.
* Horizontal topic filter chips, ordered by the topic's `sort_order`, then
  **All**, then **Unread**.
* `VSChatInbox.lastAt` captures `last_message_at` from the inbox socket, so a
  new message floats its room to the top and un-archives it live.
* Host-policy filters (no behaviour for a host that sends neither field):
  auto-archive by the row's `auto_archive_days` (idle and not unread), and
  resolve by `resolved_at` (a later message reopens it).
* `VSChatOptions.canResolve` + `VSChat.resolve()` + the per-row "Done" action,
  for a staff/CS host; off by default.
* New strings: `all`, `unread`, `markDone`, `markedDone` (en + km).

## 0.0.1

* TODO: Describe initial release.
