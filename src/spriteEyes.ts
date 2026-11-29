// 由 tools/detect_eyes.py 从 idle / blink 两帧差分自动生成，请勿手改。
// 闭眼帧与睁眼帧只在眼睛区域不同，因此差分结果与猫的尺寸、毛色、光照无关。
export interface SpriteEye { x: number; y: number; r: number }

export const SPRITE_EYES: Record<string, SpriteEye[]> = {
  mianmian: [{ x: 0.5053, y: 0.23, r: 0.0686 }, { x: 0.7269, y: 0.2233, r: 0.055 }],
  nienie: [{ x: 0.285, y: 0.2097, r: 0.0408 }, { x: 0.4442, y: 0.2158, r: 0.0353 }],
};
