enum BotIdentity { nova, pinky }

class BotCompanionInfo {
  final String displayName;
  final String persona; // matches AIRepository persona payload
  final String lifeModeContext; // matches AIRepository lifeModeContext payload
  final String? preferredTtsLanguage; // e.g., 'en-US' for Nova, 'en-GB' for Pinky
  const BotCompanionInfo({
    required this.displayName,
    required this.persona,
    required this.lifeModeContext,
    this.preferredTtsLanguage,
  });
}

const Map<BotIdentity, BotCompanionInfo> botCompanionInfo = {
  BotIdentity.nova: BotCompanionInfo(
    displayName: 'Nova',
    persona: 'nova',
    lifeModeContext: 'productivity',
    preferredTtsLanguage: 'en-US',
  ),
  BotIdentity.pinky: BotCompanionInfo(
    displayName: 'Pinky',
    persona: 'pinky',
    lifeModeContext: 'memory',
    preferredTtsLanguage: 'en-GB',
  ),
};