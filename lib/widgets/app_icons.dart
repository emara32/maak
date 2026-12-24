// Generated from the MA'AK design. Drawings use a 24 x 24 grid.
// "C" is replaced by the icon colour and "W" by its contrast colour.

class AppIconData {
  const AppIconData(this.body, {this.filled = false, this.box = 24});

  final String body;
  final bool filled;
  final double box;
}

abstract final class AppIcons {
  static const arrowBack = AppIconData(
    '<path d="M19 12H5M11 6l-6 6 6 6"/>',
  );
  static const arrowRight = AppIconData(
    '<path d="M5 12h14M13 6l6 6-6 6"/>',
  );
  static const bag = AppIconData(
    '<path d="M5 8h14l-1 12H6Z"/><path d="M9 10V6.5a3 3 0 0 1 6 0V10"/>',
  );
  static const ban = AppIconData(
    '<circle cx="12" cy="12" r="9"/><path d="M6 18L18 6"/>',
  );
  static const bank = AppIconData(
    '<path d="M4 9.5L12 4l8 5.5Z"/><path d="M6 10v7M10 10v7M14 10v7M18 10v7M4 20h16"/>',
  );
  static const bell = AppIconData(
    '<path d="M6 10a6 6 0 0 1 12 0c0 5 2 6.5 2 6.5H4S6 15 6 10Z"/><path d="M10 19.5a2 2 0 0 0 4 0"/>',
  );
  static const bellFilled = AppIconData(
    '<path d="M6 10a6 6 0 0 1 12 0c0 5 2 6.5 2 6.5H4S6 15 6 10Z"/><path d="M10 19.5a2 2 0 0 0 4 0"/>', filled: true,
  );
  static const calendar = AppIconData(
    '<rect x="3.5" y="5" width="17" height="15" rx="2.5"/><path d="M3.5 10h17M8 3v4M16 3v4"/>',
  );
  static const calendarX = AppIconData(
    '<path d="M5.5 5h13a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2h-13a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2ZM3.5 10h17M8 3v4M16 3v4M10 13.5l4 4M14 13.5l-4 4"/>',
  );
  static const camera = AppIconData(
    '<path d="M4 8a2 2 0 0 1 2-2h2l1.5-2h5L16 6h2a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2Z"/><circle cx="12" cy="12.5" r="3.5"/>',
  );
  static const car = AppIconData(
    '<path d="M3 15.5V12l2-5h10l4 5h1a1 1 0 0 1 1 1v2.5ZM7 18a2 2 0 1 0 0-.01M17 18a2 2 0 1 0 0-.01"/>',
  );
  static const carFront = AppIconData(
    '<path d="M5 16l1.5-5a2 2 0 0 1 2-1.5h7a2 2 0 0 1 2 1.5L19 16M4 16h16v3H4ZM7 19v1.5M17 19v1.5"/><circle cx="7.5" cy="17.5" r=".6"/><circle cx="16.5" cy="17.5" r=".6"/>',
  );
  static const card = AppIconData(
    '<rect x="2.5" y="5" width="19" height="14" rx="2.5"/><path d="M2.5 10h19M6.5 15h4"/>',
  );
  static const cardCheck = AppIconData(
    '<path d="M4.5 6h15a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-15a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2ZM9 12l2 2 4-4"/>',
  );
  static const caregiverHeart = AppIconData(
    '<path d="M9 8a3 3 0 1 0 0-.01M3 20c.7-3 3-5 6-5s5.3 2 6 5M18 15c-1.8-1.6-3-2.5-2-3.8.8-.9 2-.4 2 .3 0-.7 1.2-1.2 2-.3 1 1.3-.2 2.2-2 3.8Z"/>',
  );
  static const cash = AppIconData(
    '<rect x="2.5" y="6" width="19" height="12" rx="2.5"/><circle cx="12" cy="12" r="2.5"/><path d="M6 9.5v.01M18 14.5v.01"/>',
  );
  static const chat = AppIconData(
    '<path d="M5 5h14a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-8l-5 4v-4H5a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2Z"/>',
  );
  static const chatDots = AppIconData(
    '<path d="M5 5h14a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-8l-5 4v-4H5a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2Z"/><path d="M8.5 11h.01M12 11h.01M15.5 11h.01"/>',
  );
  static const check = AppIconData(
    '<path d="M5 12.5l4.5 4.5L19 7.5"/>',
  );
  static const checkCircle = AppIconData(
    '<circle cx="12" cy="12" r="10" fill="C"/><path d="M7.5 12.3l3 3 6-6.3" fill="none" stroke="W" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>', filled: true,
  );
  static const checkRing = AppIconData(
    '<path d="M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18ZM8 12.5l2.7 2.7L16 9.5"/>',
  );
  static const chevronDown = AppIconData(
    '<path d="M6 9l6 6 6-6"/>',
  );
  static const chevronRight = AppIconData(
    '<path d="M9 5l7 7-7 7"/>',
  );
  static const clip = AppIconData(
    '<path d="M20 11.5l-8 8a5 5 0 0 1-7-7l8.5-8.5a3.3 3.3 0 0 1 4.7 4.7L9.7 17.2a1.7 1.7 0 0 1-2.4-2.4L15 7.2"/>',
  );
  static const clock = AppIconData(
    '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.5V12l3 2"/>',
  );
  static const close = AppIconData(
    '<path d="M6 6l12 12M18 6L6 18"/>',
  );
  static const companion = AppIconData(
    '<path d="M9 8a3 3 0 1 0 0-.01M3 20c.7-3 3-5 6-5s5.3 2 6 5M17 9a2.5 2.5 0 1 0 0-.01M16.5 14c2.4 0 4 1.6 4.5 4.5"/>',
  );
  static const contrast = AppIconData(
    '<circle cx="12" cy="12" r="9"/><path d="M12 3v18"/><path d="M12 3a9 9 0 0 1 0 18Z" fill="currentColor"/>',
  );
  static const crash = AppIconData(
    '<path d="M4 16l1.5-5h9l3 5v3H4Z"/><path d="M16 7l3-3M18.5 9.5L21 9M14.5 6V3"/>',
  );
  static const crossCircle = AppIconData(
    '<circle cx="12" cy="12" r="10" fill="C"/><path d="M8.5 8.5l7 7M15.5 8.5l-7 7" fill="none" stroke="W" stroke-width="2.6" stroke-linecap="round"/>', filled: true,
  );
  static const doc = AppIconData(
    '<path d="M7 3.5h7l4 4V20.5H7Z"/><path d="M14 3.5v4h4M10 12h5M10 16h5"/>',
  );
  static const door = AppIconData(
    '<path d="M4 21h16M7 21V4h10v17M14 12.5h.01"/>',
  );
  static const doubleCheck = AppIconData(
    '<path d="M2.5 12.5l4 4L15 8M11 16.5L21.5 7"/>',
  );
  static const download = AppIconData(
    '<path d="M12 4v11M7.5 10.5L12 15l4.5-4.5M4 17v1.5A1.5 1.5 0 0 0 5.5 20h13a1.5 1.5 0 0 0 1.5-1.5V17"/>',
  );
  static const dropoff = AppIconData(
    '<path d="M12 2.5c4 0 7 3 7 7 0 5.2-7 12-7 12s-7-6.8-7-12c0-4 3-7 7-7ZM12 6.5V13M9.5 10.5L12 13l2.5-2.5"/>',
  );
  static const ear = AppIconData(
    '<path d="M7 9a5 5 0 0 1 10 0c0 3-3 4-3 7a3 3 0 0 1-5 2M10 9.5a2 2 0 0 1 4 0"/>',
  );
  static const edit = AppIconData(
    '<path d="M4 20h4L19 9a2.8 2.8 0 0 0-4-4L4 16Z"/><path d="M13.5 6.5l4 4"/>',
  );
  static const elderly = AppIconData(
    '<path d="M10 3.5a1.5 1.5 0 1 0 0 .01M9.5 7.5c-1.5 2.5-1.5 5 0 7.5l-1 5M9.5 15l3 5M10 9l3.5 3M15 12h1.5v8"/>',
  );
  static const enter = AppIconData(
    '<path d="M14 4h5v16h-5M3 12h11M10 8l4 4-4 4"/>',
  );
  static const expand = AppIconData(
    '<path d="M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5"/>',
  );
  static const eye = AppIconData(
    '<path d="M2.5 12C3.5 10.5 7 6 12 6s8.5 4.5 9.5 6c-1 1.5-4.5 6-9.5 6s-8.5-4.5-9.5-6Z"/><circle cx="12" cy="12" r="3"/>',
  );
  static const eyeOff = AppIconData(
    '<path d="M3 3l18 18"/><path d="M10.6 6.1A9.7 9.7 0 0 1 12 6c5 0 8.5 4.5 9.5 6a15 15 0 0 1-2.9 3.4M6.5 7.6C4.6 9 3.2 10.9 2.5 12c1 1.5 4.5 6 9.5 6 1.6 0 3-.4 4.3-1.1"/><path d="M9.9 9.9a3 3 0 0 0 4.2 4.2"/>',
  );
  static const eyeOffSimple = AppIconData(
    '<path d="M2.5 12C3.5 10.5 7 6 12 6s8.5 4.5 9.5 6c-1 1.5-4.5 6-9.5 6s-8.5-4.5-9.5-6ZM3 3l18 18"/>',
  );
  static const filter = AppIconData(
    '<path d="M4 6h16M7 12h10M10 18h4"/>',
  );
  static const flash = AppIconData(
    '<path d="M13 3L5 13.5h6L10 21l8-10.5h-6Z"/>',
  );
  static const gauge = AppIconData(
    '<path d="M4.5 17a8.5 8.5 0 1 1 15 0"/><path d="M12 13l4-4"/>',
  );
  static const gear = AppIconData(
    '<circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.7 1.7 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.7 1.7 0 0 0-1.8-.3 1.7 1.7 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.7 1.7 0 0 0-1.1-1.5 1.7 1.7 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.7 1.7 0 0 0 .3-1.8 1.7 1.7 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.7 1.7 0 0 0 1.5-1.1 1.7 1.7 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.7 1.7 0 0 0 1.8.3H9a1.7 1.7 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.7 1.7 0 0 0 1 1.5 1.7 1.7 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.7 1.7 0 0 0-.3 1.8V9a1.7 1.7 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.7 1.7 0 0 0-1.5 1Z"/>',
  );
  static const globe = AppIconData(
    '<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c2.5 2.5 3.8 5.5 3.8 9s-1.3 6.5-3.8 9c-2.5-2.5-3.8-5.5-3.8-9S9.5 5.5 12 3Z"/>',
  );
  static const graduation = AppIconData(
    '<path d="M2.5 9L12 4.5 21.5 9 12 13.5Z"/><path d="M6.5 11v4.5c1.5 1.5 3.5 2.2 5.5 2.2s4-.7 5.5-2.2V11M21.5 9v5"/>',
  );
  static const gridView = AppIconData(
    '<rect x="3.5" y="3.5" width="7" height="7" rx="2"/><rect x="13.5" y="3.5" width="7" height="7" rx="2"/><rect x="3.5" y="13.5" width="7" height="7" rx="2"/><rect x="13.5" y="13.5" width="7" height="7" rx="2"/>',
  );
  static const hand = AppIconData(
    '<path d="M8 13V5.5a1.5 1.5 0 0 1 3 0V11M11 10V4.5a1.5 1.5 0 0 1 3 0V11M14 10.5V6a1.5 1.5 0 0 1 3 0v7a7 7 0 0 1-7 7 6 6 0 0 1-5-3l-2.5-4a1.5 1.5 0 0 1 2.5-1.6L8 13"/>',
  );
  static const headset = AppIconData(
    '<path d="M4 13v-1a8 8 0 0 1 16 0v1"/><rect x="3" y="13" width="4" height="6" rx="1.5"/><rect x="17" y="13" width="4" height="6" rx="1.5"/><path d="M19 19c0 1.5-1.5 2.5-4 2.5h-2"/>',
  );
  static const heart = AppIconData(
    '<path d="M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.6-7 10-7 10Z"/>',
  );
  static const heartFilled = AppIconData(
    '<path d="M8 14C3.5 10 1 7.6 1 5C1 3 2.6 1.5 4.5 1.5C6 1.5 7.2 2.4 8 3.6C8.8 2.4 10 1.5 11.5 1.5C13.4 1.5 15 3 15 5C15 7.6 12.5 10 8 14Z" fill="C"/>', filled: true, box: 16,
  );
  static const help = AppIconData(
    '<circle cx="12" cy="12" r="9"/><path d="M9.5 9.5a2.5 2.5 0 1 1 3.5 2.3c-.6.3-1 .9-1 1.6v.4M12 17h.01"/>',
  );
  static const home = AppIconData(
    '<path d="M4 10.5L12 4l8 6.5V19a1.5 1.5 0 0 1-1.5 1.5H15v-5.5H9v5.5H5.5A1.5 1.5 0 0 1 4 19Z"/>',
  );
  static const homeFilled = AppIconData(
    '<path d="M4 10.5L12 4l8 6.5V19a1.5 1.5 0 0 1-1.5 1.5H15v-5.5H9v5.5H5.5A1.5 1.5 0 0 1 4 19Z"/>', filled: true,
  );
  static const idCard = AppIconData(
    '<rect x="3" y="5" width="18" height="14" rx="2.5"/><circle cx="9" cy="11" r="2"/><path d="M6 16c.6-1.5 1.7-2.2 3-2.2s2.4.7 3 2.2M14.5 10h3.5M14.5 13.5h3.5"/>',
  );
  static const image = AppIconData(
    '<rect x="3" y="5" width="18" height="14" rx="2.5"/><circle cx="8.5" cy="10" r="1.8"/><path d="M21 15l-5-5-8 9"/>',
  );
  static const info = AppIconData(
    '<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/>',
  );
  static const key = AppIconData(
    '<circle cx="8" cy="15" r="4"/><path d="M11 12l8-8M16 7l3 3"/>',
  );
  static const keyboard = AppIconData(
    '<rect x="2.5" y="6" width="19" height="12" rx="2.5"/><path d="M6 10h.01M9.5 10h.01M13 10h.01M16.5 10h.01M7.5 14h9"/>',
  );
  static const layers = AppIconData(
    '<path d="M12 3l9 5-9 5-9-5Z"/><path d="M3 13l9 5 9-5"/>',
  );
  static const lift = AppIconData(
    '<path d="M6 3.5h12v17H6ZM12 7l-2.5 3h5ZM12 17l-2.5-3h5Z"/>',
  );
  static const link = AppIconData(
    '<path d="M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1"/>',
  );
  static const locate = AppIconData(
    '<circle cx="12" cy="12" r="6.5"/><circle cx="12" cy="12" r="2.2" fill="C"/><path d="M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3"/>',
  );
  static const lock = AppIconData(
    '<rect x="4.5" y="10.5" width="15" height="10" rx="2.5"/><path d="M8 10.5V7.5a4 4 0 0 1 8 0v3"/><circle cx="12" cy="15.5" r="1.2" fill="C"/>',
  );
  static const lockCheck = AppIconData(
    '<rect x="4.5" y="10.5" width="15" height="10" rx="2.5"/><path d="M8 10.5V7.5a4 4 0 0 1 8 0v3"/><path d="M9.5 15.5l1.8 1.8 3.2-3.3"/>',
  );
  static const logout = AppIconData(
    '<path d="M14 4h4a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2h-4M10 16l-4-4 4-4M6 12h10"/>',
  );
  static const mail = AppIconData(
    '<rect x="3" y="5.5" width="18" height="13" rx="2.5"/><path d="M3.5 7l8.5 6 8.5-6"/>',
  );
  static const map = AppIconData(
    '<path d="M3 6.5l6-2.5 6 2.5 6-2.5v13.5l-6 2.5-6-2.5-6 2.5Z"/><path d="M9 4v13.5M15 6.5V20"/>',
  );
  static const megaphone = AppIconData(
    '<path d="M4 10v4h3l8 4V6l-8 4Z"/><path d="M18 10a3 3 0 0 1 0 4"/>',
  );
  static const message = AppIconData(
    '<path d="M4 5h16v11H9l-5 4ZM8 9h8M8 12h5"/>',
  );
  static const mic = AppIconData(
    '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5.5 11a6.5 6.5 0 0 0 13 0M12 17.5V21"/>',
  );
  static const minus = AppIconData(
    '<path d="M5 12h14"/>',
  );
  static const minusCircle = AppIconData(
    '<circle cx="12" cy="12" r="10" fill="C"/><path d="M8 12h8" stroke="W" stroke-width="2.6" stroke-linecap="round"/>', filled: true,
  );
  static const minusText = AppIconData(
    '<path d="M5 5h14a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-8l-5 4v-4H5a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2ZM8 11h8"/>',
  );
  static const moon = AppIconData(
    '<path d="M20 14.5A8.5 8.5 0 0 1 9.5 4 8.5 8.5 0 1 0 20 14.5Z"/>',
  );
  static const more = AppIconData(
    '<circle cx="12" cy="5.5" r="1.8"/><circle cx="12" cy="12" r="1.8"/><circle cx="12" cy="18.5" r="1.8"/>', filled: true,
  );
  static const navigation = AppIconData(
    '<path d="M21 3L3 10.5l7.5 3 3 7.5Z"/>',
  );
  static const palette = AppIconData(
    '<path d="M12 3a9 9 0 0 0 0 18c1.2 0 1.8-.9 1.5-1.9-.3-1.1.5-2.1 1.6-2.1H17a4 4 0 0 0 4-4c0-5.5-4-10-9-10Z"/><circle cx="7.5" cy="11" r="1"/><circle cx="10.5" cy="7" r="1"/><circle cx="15" cy="7.5" r="1"/>',
  );
  static const pause = AppIconData(
    '<circle cx="12" cy="12" r="8.5"/><path d="M10 9v6M14 9v6"/>',
  );
  static const people = AppIconData(
    '<circle cx="9" cy="8" r="3"/><path d="M3.5 19c.7-3 2.8-5 5.5-5s4.8 2 5.5 5M16 5.5a3 3 0 0 1 0 5.5M17.5 14c1.8.6 3 2.4 3.5 5"/>',
  );
  static const percent = AppIconData(
    '<path d="M18 6L6 18"/><circle cx="7.5" cy="7.5" r="2.2"/><circle cx="16.5" cy="16.5" r="2.2"/>',
  );
  static const phone = AppIconData(
    '<path d="M5 4h4l2 5-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2Z"/>',
  );
  static const phoneDevice = AppIconData(
    '<rect x="6.5" y="2.5" width="11" height="19" rx="2.5"/><path d="M10.5 18.5h3"/>',
  );
  static const pickup = AppIconData(
    '<path d="M12 2.5c4 0 7 3 7 7 0 5.2-7 12-7 12s-7-6.8-7-12c0-4 3-7 7-7ZM12 13V6.5M9.5 9L12 6.5 14.5 9"/>',
  );
  static const pin = AppIconData(
    '<path d="M12 2.5c4 0 7 3 7 7 0 5.2-7 12-7 12s-7-6.8-7-12c0-4 3-7 7-7Z"/><circle cx="12" cy="9.5" r="2.5"/>',
  );
  static const pinClock = AppIconData(
    '<path d="M12 2.5c4 0 7 3 7 7 0 5.2-7 12-7 12s-7-6.8-7-12c0-4 3-7 7-7ZM12 7v3l2 1.2"/>',
  );
  static const pinFilled = AppIconData(
    '<path d="M12 2.5c4 0 7 3 7 7 0 5.2-7 12-7 12s-7-6.8-7-12c0-4 3-7 7-7Z" fill="C"/><circle cx="12" cy="9.5" r="2.8" fill="W"/>', filled: true,
  );
  static const pinHeart = AppIconData(
    '<path d="M12 2.5c4 0 7 3 7 7 0 5.2-7 12-7 12s-7-6.8-7-12c0-4 3-7 7-7Z"/><path d="M12 12.3c-2-1.8-3-2.7-2-4 .8-.9 2-.3 2 .4 0-.7 1.2-1.3 2-.4 1 1.3 0 2.2-2 4Z"/>',
  );
  static const pinLive = AppIconData(
    '<path d="M12 2.5c4 0 7 3 7 7 0 5.2-7 12-7 12s-7-6.8-7-12c0-4 3-7 7-7Z"/><circle cx="12" cy="9.5" r="2.5"/><path d="M18.5 3.5a6 6 0 0 1 2 3M5.5 3.5a6 6 0 0 0-2 3"/>',
  );
  static const pinStop = AppIconData(
    '<path d="M12 2.5c4 0 7 3 7 7 0 5.2-7 12-7 12s-7-6.8-7-12c0-4 3-7 7-7ZM10.5 7h3a1 1 0 0 1 1 1v3a1 1 0 0 1-1 1h-3a1 1 0 0 1-1-1V8a1 1 0 0 1 1-1Z"/>',
  );
  static const plane = AppIconData(
    '<path d="M10.5 3.5c0-.8.7-1.5 1.5-1.5s1.5.7 1.5 1.5V9l7 4v2l-7-2v4.5l2 1.5v1.5L12 20l-3.5 1.5V20l2-1.5V13l-7 2v-2l7-4Z"/>',
  );
  static const plate = AppIconData(
    '<rect x="2.5" y="7" width="19" height="10" rx="2"/><path d="M6 12h2M10 12h2M14.5 12h3.5"/>',
  );
  static const plus = AppIconData(
    '<path d="M12 5v14M5 12h14"/>',
  );
  static const plusCircle = AppIconData(
    '<path d="M12 8v8M8 12h8M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18Z"/>',
  );
  static const power = AppIconData(
    '<path d="M12 3.5v8"/><path d="M7 6.5a7.5 7.5 0 1 0 10 0"/>',
  );
  static const pulse = AppIconData(
    '<path d="M3 12h4l2-5 4 10 2-5h6"/>',
  );
  static const ramp = AppIconData(
    '<path d="M3 19h18M3 19l14-8h4M6 11.5a1.5 1.5 0 1 0 0 .01"/>',
  );
  static const rampLine = AppIconData(
    '<path d="M3 19h18M3 19l14-8h4"/>',
  );
  static const rampPerson = AppIconData(
    '<path d="M3 19h18M3 19l14-8h4M7 7.4a1.6 1.6 0 1 0 0 .01M7 10.5v3.5h3.5"/>',
  );
  static const receipt = AppIconData(
    '<path d="M6 3h12v18l-3-2-3 2-3-2-3 2Z"/><path d="M9 8h6M9 12h6"/>',
  );
  static const refresh = AppIconData(
    '<path d="M19.5 12a7.5 7.5 0 1 1-2.2-5.3L20 9"/><path d="M20 4.5V9h-4.5"/>',
  );
  static const route = AppIconData(
    '<path d="M6 19a2 2 0 1 0 0-.01M18 7a2 2 0 1 0 0-.01M8 19h7a3 3 0 0 0 0-6H9a3 3 0 0 1 0-6h7"/>',
  );
  static const search = AppIconData(
    '<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>',
  );
  static const seat = AppIconData(
    '<path d="M7 4h5a2 2 0 0 1 2 2v7H7Z"/><path d="M5 13h12a2 2 0 0 1 2 2v2H5ZM7 17v3M17 17v3"/>',
  );
  static const send = AppIconData(
    '<path d="M4 12l16-8-6 16-2.5-6.5Z"/><path d="M11.5 13.5L20 4"/>',
  );
  static const share = AppIconData(
    '<circle cx="18" cy="5.5" r="2.5"/><circle cx="6" cy="12" r="2.5"/><circle cx="18" cy="18.5" r="2.5"/><path d="M8.2 10.8l7.6-4M8.2 13.2l7.6 4"/>',
  );
  static const shield = AppIconData(
    '<path d="M12 3l7 3v5c0 4.5-3 8.2-7 10-4-1.8-7-5.5-7-10V6l7-3Z"/>',
  );
  static const shieldAlert = AppIconData(
    '<path d="M12 3l7 3v5c0 4.5-3 8.2-7 10-4-1.8-7-5.5-7-10V6l7-3Z"/><path d="M12 8.5v4M12 15.5h.01"/>',
  );
  static const shieldCheck = AppIconData(
    '<path d="M12 3l7 3v5c0 4.5-3 8.2-7 10-4-1.8-7-5.5-7-10V6l7-3Z"/><path d="M9 12l2 2 4-4"/>',
  );
  static const shieldLock = AppIconData(
    '<path d="M12 3l7 3v5c0 4.5-3 8.2-7 10-4-1.8-7-5.5-7-10V6l7-3Z"/><rect x="9.5" y="10.5" width="5" height="4.5" rx="1"/><path d="M10.5 10.5V9a1.5 1.5 0 0 1 3 0v1.5"/>',
  );
  static const sparkle = AppIconData(
    '<path d="M12 3l1.8 4.2L18 9l-4.2 1.8L12 15l-1.8-4.2L6 9l4.2-1.8Z"/><path d="M18.5 14.5l.9 2.1 2.1.9-2.1.9-.9 2.1-.9-2.1-2.1-.9 2.1-.9Z"/>',
  );
  static const speaker = AppIconData(
    '<path d="M4 9h4l5-4v14l-5-4H4Z"/><path d="M16.5 8.5a5 5 0 0 1 0 7"/>',
  );
  static const speechToText = AppIconData(
    '<path d="M6 3a3 3 0 0 1 3 3v4a3 3 0 0 1-6 0V6a3 3 0 0 1 3-3ZM1 10a5 5 0 0 0 10 0M6 15v3M14 8h7M14 12h7M14 16h5"/>',
  );
  static const star = AppIconData(
    '<path d="M12 2.8l2.75 5.7 6.25.85-4.55 4.35 1.1 6.2L12 16.9l-5.55 3 1.1-6.2L3 9.35l6.25-.85Z" fill="C" stroke="C" stroke-width="1.4" stroke-linejoin="round"/>', filled: true,
  );
  static const starSolid = AppIconData(
    '<path d="M12 3l2.7 5.6 6.1.8-4.5 4.2 1.1 6.1L12 16.8 6.6 19.7l1.1-6.1-4.5-4.2 6.1-.8Z"/>', filled: true,
  );
  static const strap = AppIconData(
    '<path d="M6 4l12 16M18 4L6 20"/><rect x="9" y="9" width="6" height="6" rx="1.5"/>',
  );
  static const sun = AppIconData(
    '<circle cx="12" cy="12" r="4"/><path d="M12 2.5v2M12 19.5v2M4.6 4.6l1.4 1.4M18 18l1.4 1.4M2.5 12h2M19.5 12h2M4.6 19.4L6 18M18 6l1.4-1.4"/>',
  );
  static const symbols = AppIconData(
    '<path d="M5 3h4a2 2 0 0 1 2 2v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2ZM15 3h4a2 2 0 0 1 2 2v4a2 2 0 0 1-2 2h-4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2ZM5 13h4a2 2 0 0 1 2 2v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4a2 2 0 0 1 2-2ZM5.5 7l1.5 1.5L9 5.5M15 7h4M17 5v4M15 15l4 4M19 15l-4 4"/>',
  );
  static const taxi = AppIconData(
    '<path d="M4 15.5V12l2-5h10l3 5h1v3.5ZM7.5 18a1.5 1.5 0 1 0 0-.01M16.5 18a1.5 1.5 0 1 0 0-.01"/>',
  );
  static const textSize = AppIconData(
    '<path d="M4 7V5h11v2M9.5 5v14M7.5 19h4M14 12v-1.5h7V12M17.5 10.5V19M16 19h3"/>',
  );
  static const timer = AppIconData(
    '<circle cx="12" cy="13" r="8"/><path d="M12 9v4l2.5 1.5M9.5 2.5h5"/>',
  );
  static const tool = AppIconData(
    '<path d="M14.5 6.5a4 4 0 0 0-5 5L4 17l3 3 5.5-5.5a4 4 0 0 0 5-5L15 12l-3-3Z"/>',
  );
  static const touch = AppIconData(
    '<path d="M9 11V5.5a1.5 1.5 0 0 1 3 0V10l5 1.2a2 2 0 0 1 1.5 2.3l-.9 4.5a3 3 0 0 1-3 2.5H11a3 3 0 0 1-2.4-1.2L5.5 15a1.5 1.5 0 0 1 2.3-1.9L9 14.5"/>',
  );
  static const trash = AppIconData(
    '<path d="M5 7h14M10 7V4.5h4V7M7 7l1 13h8l1-13M10.5 11v5M13.5 11v5"/>',
  );
  static const trend = AppIconData(
    '<path d="M4 17l5.5-5.5 4 4L20 9"/><path d="M15 8.5h5v5"/>',
  );
  static const turnRight = AppIconData(
    '<path d="M7 20v-7a4 4 0 0 1 4-4h8"/><path d="M15 5l4 4-4 4"/>',
  );
  static const upload = AppIconData(
    '<path d="M12 15V4M7.5 8.5L12 4l4.5 4.5M4 15v3a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-3"/>',
  );
  static const user = AppIconData(
    '<circle cx="12" cy="8" r="4"/><path d="M4 20c1.5-3.5 4.5-5 8-5s6.5 1.5 8 5"/>',
  );
  static const userFilled = AppIconData(
    '<circle cx="12" cy="8" r="4"/><path d="M4 20c1.5-3.5 4.5-5 8-5s6.5 1.5 8 5"/>', filled: true,
  );
  static const userPlus = AppIconData(
    '<circle cx="10" cy="8" r="4"/><path d="M3 20c1.5-3.5 4-5 7-5 1.6 0 3 .4 4.2 1.2M17 15v6M14 18h6"/>',
  );
  static const van = AppIconData(
    '<path d="M2.5 15.5V9a2 2 0 0 1 2-2h9l4 4h1.5a2 2 0 0 1 2 2v2.5ZM7 18.5a2 2 0 1 0 0-.01M17 18.5a2 2 0 1 0 0-.01"/>',
  );
  static const verified = AppIconData(
    '<path d="M12 2.5l2.4 1.7 2.9-.2.9 2.8 2.4 1.7-.9 2.8.9 2.8-2.4 1.7-.9 2.8-2.9-.2L12 21.5l-2.4-1.7-2.9.2-.9-2.8-2.4-1.7.9-2.8-.9-2.8 2.4-1.7.9-2.8 2.9.2Z" fill="C"/><path d="M8.5 12.2l2.4 2.4 4.6-4.8" fill="none" stroke="W" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>', filled: true,
  );
  static const vibrate = AppIconData(
    '<rect x="8" y="4" width="8" height="16" rx="2"/><path d="M4.5 9v6M19.5 9v6"/>',
  );
  static const volume = AppIconData(
    '<path d="M4 9h4l5-4v14l-5-4H4ZM16.5 8.5a5 5 0 0 1 0 7M19 6a8.5 8.5 0 0 1 0 12"/>',
  );
  static const walker = AppIconData(
    '<path d="M12 3.5a1.5 1.5 0 1 0 0 .01M11 7.5l-2 5 3 2 1 5.5M9 12.5l-2.5 7.5M12.5 8.5l3 3M17 10v10"/>',
  );
  static const wallet = AppIconData(
    '<rect x="6" y="2.5" width="12" height="19" rx="2.5"/><path d="M10.5 18.5h3"/><rect x="8.5" y="7" width="7" height="5" rx="1.2"/><path d="M13 9.5h.01"/>',
  );
  static const wheelchair = AppIconData(
    '<path d="M11 3.5a1.5 1.5 0 1 0 0 .01M11 7v6h5l2 5M11 10h4M8.5 10.5A5 5 0 1 0 15 17"/>',
  );
  static const wifiOff = AppIconData(
    '<path d="M4 4l16 16M8.5 16a5 5 0 0 1 7 0M5.5 12.5a9.5 9.5 0 0 1 4-2.3M14 10a9.5 9.5 0 0 1 4.5 2.5M3 9a14 14 0 0 1 4-2.5M11 5.5a14 14 0 0 1 10 3.5"/><path d="M12 19.5v.01"/>',
  );
  static const work = AppIconData(
    '<rect x="3" y="7" width="18" height="13" rx="2.5"/><path d="M9 7V5a1.5 1.5 0 0 1 1.5-1.5h3A1.5 1.5 0 0 1 15 5v2M3 12.5h18"/>',
  );
}
