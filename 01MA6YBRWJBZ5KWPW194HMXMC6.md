---
id: 01MA6YBRWJBZ5KWPW194HMXMC6
title: "Chat input #room suggestions throw on a malformed canonical alias"
status: backlog
ready: false
creator: Kinan
goal: "Typing #x in the chat input never throws because of another room's alias state."
context: |-
  [low] lib/pages/chat/input_bar.dart:213 and :220: tryGet<String>('alias')!.localpart! and l.localpart! use the String extension, which returns null unless the id is strictly valid. An m.room.canonical_alias with alias 'foo' (or bad alt_aliases entry) in ANY joined room throws inside the Autocomplete optionsBuilder (getSuggestions, called from :419).
  Repro: join a room whose canonical alias content is {"alias":"x"}, type '#a' in any chat: #room suggestions break.
  Class: '!' on a parse of untrusted room state.
  Fix: '?.localpart?.toLowerCase().contains(...) == true'.
definition-of-done: Malformed alias is skipped
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:43:03Z
updated-at: 2026-12-19T10:43:03Z
---

# Chat input #room suggestions throw on a malformed canonical alias

## Definition of Done

- [ ] Malformed alias is skipped
- [ ] Test with alias 'foo'

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

