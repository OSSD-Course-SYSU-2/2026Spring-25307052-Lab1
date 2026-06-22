export interface ColorSet {
  primary: string;
  primaryLight: string;
  secondary: string;
  secondaryLight: string;
  textPrimary: string;
  textSecondary: string;
  background: string;
  cardBg: string;
  success: string;
  warning: string;
  error: string;
  divider: string;
  shadow: string;
}

export interface ShadowStyle {
  radius: number;
  color: string;
  offsetX: number;
  offsetY: number;
  alpha: number;
}

export interface ShadowSet {
  card: ShadowStyle;
  button: ShadowStyle;
}

export interface RadiusSet {
  card: number;
  button: number;
  input: number;
}

export interface TitleFont {
  size: number;
  weight: FontWeight;
}

export interface SubtitleFont {
  size: number;
  weight: FontWeight;
}

export interface BodyFont {
  size: number;
  weight: FontWeight;
}

export interface CaptionFont {
  size: number;
  weight: FontWeight;
}

export interface FontSet {
  title: TitleFont;
  subtitle: SubtitleFont;
  body: BodyFont;
  caption: CaptionFont;
}

export const COLORS: ColorSet = {
  primary: '#4F9D9E',
  primaryLight: '#E0F2F1',
  secondary: '#FFB74D',
  secondaryLight: '#FFF3E0',
  textPrimary: '#2C3E50',
  textSecondary: '#7F8C8D',
  background: '#F8F9FA',
  cardBg: '#FFFFFF',
  success: '#4CAF50',
  warning: '#FF9800',
  error: '#F44336',
  divider: '#EEEEEE',
  shadow: '#1A000000',
};

export const SHADOWS: ShadowSet = {
  card: { radius: 12, color: COLORS.shadow, offsetX: 0, offsetY: 2, alpha: 0.08 },
  button: { radius: 24, color: COLORS.shadow, offsetX: 0, offsetY: 4, alpha: 0.1 },
};

export const RADIUS: RadiusSet = {
  card: 16,
  button: 24,
  input: 12,
};

export const FONTS: FontSet = {
  title: { size: 28, weight: FontWeight.Bold },
  subtitle: { size: 18, weight: FontWeight.Medium },
  body: { size: 14, weight: FontWeight.Normal },
  caption: { size: 12, weight: FontWeight.Normal },
};