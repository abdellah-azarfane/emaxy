;;; ember-lib.el --- Shared utilities for ember theme family -*- lexical-binding: t; -*-

;; Author: Hossam Saraya

;;; Commentary:

;; CIELAB-based tint helper for computing perceptually balanced diff colors.
;; Used by ember, ember-soft, and ember-light themes.

;;; Code:

(require 'color)

(defun ember--lab-tint (bg-hex accent-hex delta-L chroma)
  "Tint BG-HEX toward ACCENT-HEX in CIELAB space.
DELTA-L: perceptual lightness offset (auto-adapts: lighter for dark bg, darker for light bg).
CHROMA: color intensity to inject along the bg→accent hue direction.
Returns a hex color string, or nil if BG-HEX is nil."
  (when (and bg-hex accent-hex)
  (let* ((bg-rgb (color-name-to-rgb bg-hex))
         (accent-rgb (color-name-to-rgb accent-hex))
         (bg-lab (apply #'color-srgb-to-lab bg-rgb))
         (accent-lab (apply #'color-srgb-to-lab accent-rgb))
         (bg-L (nth 0 bg-lab))
         (bg-a (nth 1 bg-lab))
         (bg-b (nth 2 bg-lab))
         ;; Hue angle from bg to accent in a*b* plane
         (da (- (nth 1 accent-lab) bg-a))
         (db (- (nth 2 accent-lab) bg-b))
         (angle (atan db da))
         ;; Auto-adapt: darken for light themes, lighten for dark
         (effective-dL (if (> bg-L 50) (- delta-L) delta-L))
         ;; Scale chroma down on light backgrounds (more visible there)
         (effective-C (if (> bg-L 50) (* chroma 0.7) chroma))
         ;; Compute new Lab coordinates
         (new-L (+ bg-L effective-dL))
         (new-a (+ bg-a (* effective-C (cos angle))))
         (new-b (+ bg-b (* effective-C (sin angle))))
         ;; Convert back, clamp to sRGB gamut
         (rgb (color-lab-to-srgb new-L new-a new-b))
         (clamped (mapcar (lambda (x) (max 0.0 (min 1.0 x))) rgb)))
    (apply #'color-rgb-to-hex (append clamped (list 2))))))

;; Diff hue targets — proper diff colors, not theme accents.
;; Forest green (H_ab=135°) and warm red (H_ab=25°) are universally
;; recognized diff hues. We define reference points for the tint helper
;; to compute hue directions from.
;; Light theme references — warm, pastel-friendly hues
(defconst ember--diff-green "#50a060" "Reference green for diff hue (light themes).")
(defconst ember--diff-red   "#c05040" "Reference red for diff hue (light themes).")
(defconst ember--diff-yellow "#b0a030" "Reference yellow for diff hue direction.")

;; Dark theme references — cleaner hues that avoid muddy browns on dark bg
(defconst ember--diff-green-dark "#40a868" "Reference green for diff hue (dark themes).")
(defconst ember--diff-red-dark   "#c04055" "Reference crimson for diff hue (dark themes).")

;; Three-tier convenience wrappers:
;;   base:      L*+3,  C=8   — unfocused hunks, subtle tint
;;   highlight: L*+6,  C=15  — active hunk, clear tint
;;   refine:    L*+14, C=28  — word-level changes, draws the eye
;; Light themes auto-scale: chroma ×0.7

(defun ember--diff-base (bg accent) (ember--lab-tint bg accent 3 8))
(defun ember--diff-hl   (bg accent) (ember--lab-tint bg accent 6 15))
(defun ember--diff-ref  (bg accent) (ember--lab-tint bg accent 14 28))

(provide 'ember-lib)

;;; ember-lib.el ends here
