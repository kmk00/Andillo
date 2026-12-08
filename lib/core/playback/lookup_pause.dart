/// Decides whether opening a dictionary lookup should pause playback.
///
/// Playback pauses only when all three conditions hold:
/// * the user enabled the auto-pause preference,
/// * the player was actually playing when the lookup opened,
/// * the lookup popup managed to open.
///
/// The player never resumes on its own; after an auto-pause the user has to
/// press play again.
bool shouldAutoPauseForLookup({
  required bool autoPauseEnabled,
  required bool playing,
  required bool popupOpened,
}) {
  return autoPauseEnabled && playing && popupOpened;
}
