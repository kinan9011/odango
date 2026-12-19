---
id: 01MA6YAP1P2JCNQE0K9QTTK30A
title: Incoming call key events are trusted without encryption or sender checks and malformed content throws
status: backlog
ready: false
creator: Kinan
goal: Only encrypted key events from a device of an active member are accepted; malformed content is ignored.
context: |-
  [low] lib/pages/call/call_view_model.dart:71-93, lib/utils/matrix_live_kit_calls/call_keys_event_content.dart:49-80, stream at matrix_live_kit_call.dart:72.
  - SDK emits plaintext to-device events too (matrix client.dart:2825-2847): an unencrypted key event is accepted; a malicious homeserver can set a fake frame key for any sender (denies us that person's media).
  - claimedDeviceId is not checked against the Olm sending device.
  - Sender not checked against active members.
  - Malformed content (bad casts, bad base64) throws in an async listener as an uncaught error.
  Class: trust boundary on remote input.
  Fix direction: require encryptedContent != null, check device/sender against active membership, tryGet parsing in try/catch.
definition-of-done: Plaintext and non-member key events are rejected
tags:
  - bughunt
  - chat
blocked-by: []
related: []
follows: 01MA595JG8ZNNJAEBRPJNK5MXX
commits: []
created-at: 2026-12-19T10:42:27Z
updated-at: 2026-12-19T10:42:27Z
---

# Incoming call key events are trusted without encryption or sender checks and malformed content throws

## Definition of Done

- [ ] Plaintext and non-member key events are rejected
- [ ] Malformed key content does not throw uncaught errors

## Options

- [ ] brainstorm
- [ ] planning

## Plan

<Steps, in order — filled in by the pre-process step, or by you.>

## Progress

