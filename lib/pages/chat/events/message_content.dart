// SPDX-FileCopyrightText: 2019-Present Christian Kußowski
// SPDX-FileCopyrightText: 2019-Present Contributors to FluffyChat
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:matrix/matrix.dart';
import 'package:odango/config/setting_keys.dart';
import 'package:odango/l10n/l10n.dart';
import 'package:odango/pages/chat/events/album_bubble.dart';
import 'package:odango/pages/chat/events/link_preview_card.dart';
import 'package:odango/pages/chat/events/poll.dart';
import 'package:odango/pages/chat/events/video_player.dart';
import 'package:odango/pages/chat/events/view_once.dart';
import 'package:odango/pages/chat/round_video/round_video_rules.dart';
import 'package:odango/pages/image_viewer/image_viewer.dart';
import 'package:odango/utils/chat/text_direction.dart';
import 'package:odango/utils/link_preview.dart';
import 'package:odango/utils/location/beacon_names.dart';
import 'package:odango/utils/location/geo_uri.dart';
import 'package:odango/utils/matrix_sdk_extensions/filament_gallery.dart';
import 'package:odango/utils/media/album_grouper.dart';
import 'package:odango/utils/visible_id.dart';

import '../../../config/app_config.dart';
import '../../../utils/chat/room_mention.dart';
import '../../../utils/event_checkbox_extension.dart';
import '../../../utils/html_limits.dart';
import '../../../utils/platform_infos.dart';
import '../../../utils/url_launcher.dart';
import 'audio_player.dart';
import 'cute_events.dart';
import 'html_message.dart';
import 'image_bubble.dart';
import 'live_location_bubble.dart';
import 'map_bubble.dart';
import 'message_download_content.dart';
import 'round_video_bubble.dart';

class MessageContent extends StatelessWidget {
  final Event event;
  final Color textColor;
  final Color linkColor;
  final void Function(Event)? onInfoTab;
  final BorderRadius borderRadius;
  final Timeline timeline;
  final bool selected;
  final Set<String> bigEmojis;

  const MessageContent(
    this.event, {
    this.onInfoTab,
    super.key,
    required this.timeline,
    required this.textColor,
    required this.linkColor,
    required this.borderRadius,
    required this.selected,
    required this.bigEmojis,
  });

  @override
  Widget build(BuildContext context) {
    const fontSize = AppConfig.messageFontSize;
    final buttonTextColor = textColor;
    switch (event.type) {
      case EventTypes.Message:
      case EventTypes.Encrypted:
      case EventTypes.Sticker:
        final album = AlbumScope.of(context);
        if (!event.redacted && album?.roleOf(event) == AlbumRole.leader) {
          return AlbumBubble(
            events: album!.albumOf(event)!,
            timeline: timeline,
            borderRadius: borderRadius,
            caption: album.captionOf(event),
            textColor: textColor,
          );
        }
        switch (event.messageType) {
          case filamentGalleryMessageType:
            final attachments = event.filamentGalleryAttachments;
            if (attachments.isEmpty) continue textmessage;
            final caption = event.content.tryGet<String>('body');
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final attachment in attachments)
                  MessageDownloadContent(
                    attachment,
                    textColor: textColor,
                    linkColor: linkColor,
                  ),
                if (caption != null && caption.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 8,
                    ),
                    child: Text(
                      stripBidiOverrides(caption),
                      style: TextStyle(color: textColor, fontSize: fontSize),
                    ),
                  ),
              ],
            );
          case MessageTypes.Image:
          case MessageTypes.Sticker:
            if (event.redacted) continue textmessage;
            final maxSize = event.messageType == MessageTypes.Sticker
                ? 128.0
                : 256.0;
            final w = event.content
                .tryGetMap<String, Object?>('info')
                ?.tryGet<int>('w');
            final h = event.content
                .tryGetMap<String, Object?>('info')
                ?.tryGet<int>('h');
            var width = maxSize;
            var height = maxSize;
            var fit = event.messageType == MessageTypes.Sticker
                ? BoxFit.contain
                : BoxFit.cover;
            if (w != null && h != null && w > 0 && h > 0) {
              fit = BoxFit.contain;
              if (w > h) {
                width = maxSize;
                height = max(32, maxSize * (h / w));
              } else {
                height = maxSize;
                width = max(32, maxSize * (w / h));
              }
            }
            return ViewOnceGate(
              event: event,
              child: ImageBubble(
                event,
                width: width,
                height: height,
                fit: fit,
                borderRadius: borderRadius,
                timeline: timeline,
                textColor: textColor,
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => ImageViewer(
                    event,
                    timeline: timeline,
                    outerContext: context,
                  ),
                ),
              ),
            );
          case CuteEventContent.eventType:
            return CuteContent(event);
          case MessageTypes.Audio:
            if (PlatformInfos.isMobile ||
                PlatformInfos.isMacOS ||
                PlatformInfos.isWeb ||
                PlatformInfos.isLinux) {
              return AudioPlayerWidget(
                event,
                color: textColor,
                linkColor: linkColor,
                fontSize: fontSize,
              );
            }
            return MessageDownloadContent(
              event,
              textColor: textColor,
              linkColor: linkColor,
            );
          case MessageTypes.Video:
            if (RoundVideoRules.isRound(event.content)) {
              return ViewOnceGate(
                event: event,
                child: RoundVideoBubble(event, timeline: timeline),
              );
            }
            return ViewOnceGate(
              event: event,
              child: EventVideoPlayer(
                event,
                textColor: textColor,
                linkColor: linkColor,
                timeline: timeline,
              ),
            );
          case MessageTypes.File:
            return MessageDownloadContent(
              event,
              textColor: textColor,
              linkColor: linkColor,
            );
          case MessageTypes.Location:
            final point = GeoUri.parse(event.content.tryGet<String>('geo_uri'));
            if (point == null) continue textmessage;
            return MapBubble(
              onTap: () => UrlLauncher(
                context,
                GeoUri.format(point.lat, point.lon),
              ).launchUrl(),
              latitude: point.lat,
              longitude: point.lon,
            );
          case MessageTypes.Text:
          case MessageTypes.Notice:
          case MessageTypes.Emote:
          case MessageTypes.None:
          textmessage:
          default:
            if (event.redacted) {
              return RedactionWidget(
                event: event,
                buttonTextColor: buttonTextColor,
                onInfoTab: onInfoTab,
                fontSize: fontSize,
              );
            }
            var html =
                capHtmlInput(
                  AppSettings.renderHtml.value && event.isRichMessage
                      ? event.formattedText
                      : null,
                ) ??
                event.body.replaceAll('<', '&lt;').replaceAll('>', '&gt;');
            if (event.messageType == MessageTypes.Emote) {
              html = '* $html';
            }

            final bigEmotes =
                !event.isRichMessage && bigEmojis.contains(event.body);

            final previewUrl = linkPreviewsShown(event.room)
                ? firstPreviewUrl(
                    stripBidiOverrides(
                      event.calcUnlocalizedBody(hideReply: true),
                    ),
                  )
                : null;

            final message = Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 13,
                top: 8,
                end: 13,
              ),
              child: HtmlMessage(
                html: html,
                textColor: textColor,
                room: event.room,
                fontSize: AppConfig.messageFontSize * (bigEmotes ? 5 : 1),
                linkStyle: TextStyle(
                  color: linkColor,
                  fontSize: AppConfig.messageFontSize,
                  decoration: TextDecoration.underline,
                  decorationColor: linkColor,
                ),
                onOpen: (url) => UrlLauncher(context, url.url).launchUrl(),
                eventId: event.eventId,
                roomMention: isRoomMention(event),
                checkboxCheckedEvents: event.aggregatedEvents(
                  timeline,
                  EventCheckboxRoomExtension.relationshipType,
                ),
              ),
            );
            if (previewUrl == null) return message;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                message,
                LinkPreviewCard(
                  preview: fetchLinkPreview(event.room.client, previewUrl),
                  url: previewUrl,
                  client: event.room.client,
                  outgoing: event.senderId == event.room.client.userID,
                ),
              ],
            );
        }
      case PollEventContent.startType:
        if (event.redacted) {
          return RedactionWidget(
            event: event,
            buttonTextColor: buttonTextColor,
            onInfoTab: onInfoTab,
            fontSize: fontSize,
          );
        }
        return PollWidget(event: event, timeline: timeline);
      case BeaconNames.infoUnstable:
      case BeaconNames.infoStable:
        return LiveLocationBubble(event: event, textColor: textColor);
      case EventTypes.CallInvite:
        return FutureBuilder<User?>(
          future: event.fetchSenderUser(),
          builder: (context, snapshot) {
            return _ButtonContent(
              label: L10n.of(context).startedACall(
                inlineName(
                  snapshot.data?.calcDisplayname() ??
                      event.senderFromMemoryOrFallback.calcDisplayname(),
                ),
              ),
              icon: '📞',
              textColor: buttonTextColor,
              onPressed: () => onInfoTab!(event),
              fontSize: fontSize,
            );
          },
        );
      default:
        return FutureBuilder<User?>(
          future: event.fetchSenderUser(),
          builder: (context, snapshot) {
            return _ButtonContent(
              label: L10n.of(context).userSentUnknownEvent(
                inlineName(
                  snapshot.data?.calcDisplayname() ??
                      event.senderFromMemoryOrFallback.calcDisplayname(),
                ),
                visibleId(event.type),
              ),
              icon: 'ℹ️',
              textColor: buttonTextColor,
              onPressed: () => onInfoTab!(event),
              fontSize: fontSize,
            );
          },
        );
    }
  }
}

class RedactionWidget extends StatelessWidget {
  const RedactionWidget({
    super.key,
    required this.event,
    required this.buttonTextColor,
    required this.onInfoTab,
    required this.fontSize,
  });

  final Event event;
  final Color buttonTextColor;
  final void Function(Event p1)? onInfoTab;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<User?>(
      future: event.redactedBecause?.fetchSenderUser(),
      builder: (context, snapshot) {
        final reason = event.redactedBecause?.content.tryGet<String>('reason');
        final redactedBy = inlineName(
          snapshot.data?.calcDisplayname() ??
              event.redactedBecause?.senderId.localpart ??
              L10n.of(context).user,
        );
        return _ButtonContent(
          label: reason == null
              ? L10n.of(context).redactedBy(redactedBy)
              : L10n.of(
                  context,
                ).redactedByBecause(redactedBy, inlineName(reason)),
          icon: '🗑️',
          textColor: buttonTextColor.withAlpha(128),
          onPressed: () => onInfoTab!(event),
          fontSize: fontSize,
        );
      },
    );
  }
}

class _ButtonContent extends StatelessWidget {
  final void Function() onPressed;
  final String label;
  final String icon;
  final Color? textColor;
  final double fontSize;

  const _ButtonContent({
    required this.label,
    required this.icon,
    required this.textColor,
    required this.onPressed,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onPressed,
        child: Text(
          '$icon  $label',
          style: TextStyle(color: textColor, fontSize: fontSize),
        ),
      ),
    );
  }
}
