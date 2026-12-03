/// Egyptian Holy Quran Radio, Cairo (إذاعة القرآن الكريم من القاهرة).
///
/// Stream source (checked 2026-12-03): radiojar mount `8s5u5tpdtwzuv`,
/// listed for this station by makkahlive.net and served from radiojar hosts
/// per radio.dubbeh.net's stream-health check (MP3, audio/mpeg). The
/// station's own site (misrquran.gov.eg) loads its player with JavaScript,
/// so the URL could not be matched there. The cloud build environment
/// blocks the host, so it has NOT been played yet: test on a device.
///
/// Rights: the station belongs to Maspero (National Media Authority).
/// Ask for permission before a store release, and never use the station's
/// arch logo or present the app as the official station.
abstract final class QuranRadioStation {
  static const id = 'quran_cairo';
  static const streamUrl = 'https://stream.radiojar.com/8s5u5tpdtwzuv';
}
