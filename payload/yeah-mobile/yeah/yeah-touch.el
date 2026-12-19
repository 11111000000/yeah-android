;;; yeah-touch.el --- touch layer of the Yeah Mobile UI -*- lexical-binding: t; -*-
;;
;; Copyright (C) 2026  Petr Kosov
;;
;; This file is part of Yeah.
;;
;; Yeah is free software: you can redistribute it and/or modify
;; it under the terms of the Apache License, Version 2.0.

;;; Commentary:
;;
;; The touch layer of the Yeah Mobile interface (i146), for the
;; official Emacs Android port.  Everything below activates only under
;; the Android window system and relies on built-in facilities: the
;; tool bar with on-screen key modifiers, the context menu, touch
;; selection gestures, pixel scrolling and the system input method.
;; The projection logic lives in `yeah-ui'; this file only wires the
;; input and chrome around it.
;;
;; Tool bar icons are placeholders from etc/images; the button set is
;; an owner decision and may grow into per-mode compositions.

;;; Code:

(defvar yeah-touch--tool-bar-map
  (let ((map (make-sparse-keymap)))
    ;; Icons are the Yeah Mobile set shipped in assets/etc/images/yeah:
    ;; drawn for the phone instead of the stock desktop placeholders.
    (tool-bar-local-item "yeah/yeah-ask" #'yeah-journal-ask-command
                         'ask map)
    (tool-bar-local-item "yeah/yeah-stop" #'yeah-journal-cancel-command
                         'cancel map)
    (tool-bar-local-item "yeah/yeah-next" #'yeah-journal-goto-next 'next map)
    ;; Long-press is reserved for drag selection, so the context menu
    ;; gets its own button.
    (tool-bar-local-item "yeah/yeah-menu" #'context-menu-open 'menu map)
    (tool-bar-local-item "copy" #'clipboard-kill-ring-save 'copy map
                         :enable 'mark-active)
    (tool-bar-local-item "paste" #'yank 'paste map)
    (tool-bar-local-item "yeah/yeah-zoom-in" #'text-scale-increase
                         'zoom-in map)
    (tool-bar-local-item "yeah/yeah-zoom-out" #'text-scale-decrease
                         'zoom-out map)
    (tool-bar-local-item "yeah/yeah-doctor" #'yeah-doctor-ui-open
                         'doctor map)
    (tool-bar-local-item "yeah/yeah-backup" #'yeah-splash--backup-open
                         'backup map)
    (tool-bar-local-item "yeah/yeah-theme" #'yeah-mobile--theme-toggle
                         'theme map)
    map))

(defvar yeah-mobile--notify-turn-end-enabled t
  "When non-nil, a completed turn posts a system notification.")

(defun yeah-mobile--notify-turn-end (session type fields id)
  "Post a system notification when a whole turn completes.
An observer of `yeah-events-write-functions': the walk of the agent
continues with the screen off, and the person deserves a tap that
the answer has arrived."
  (when (and yeah-mobile--notify-turn-end-enabled
             (equal type "turn-end")
             (fboundp 'android-notifications-notify))
    (android-notifications-notify
     :title "Yeah Mobile"
     :body "Ответ готов — ход завершён."
     :urgency 'normal)))

(when (eq window-system 'android)
  ;; Per-buffer zoom in every tool bar: the person asked for the zoom
  ;; available everywhere, on top of the standard C-x C-+ key.
  (let ((global-map-value (default-value 'tool-bar-map)))
    (tool-bar-local-item "yeah/yeah-zoom-in" #'text-scale-increase
                         'global-zoom-in global-map-value)
    (tool-bar-local-item "yeah/yeah-zoom-out" #'text-scale-decrease
                         'global-zoom-out global-map-value))

  ;; A phone screen reads better without the desktop mode-line
  ;; furniture (the walk of 2026-12-19).
  (setopt mode-line-compact t)

  ;; The observer lives with the touch layer: it is the mobile
  ;; integration point of the events kernel.
  (add-hook 'yeah-events-write-functions #'yeah-mobile--notify-turn-end)

  ;; Tool bar under the thumb plus on-screen Ctrl/Shift/Meta keys.
  (tool-bar-mode 1)
  (modifier-bar-mode 1)
  (when (boundp 'tool-bar-position)
    (setopt tool-bar-position 'bottom))

  ;; Pixel scrolling for touch gestures.
  (pixel-scroll-precision-mode 1)
  (setq touch-screen-precision-scroll t)

  ;; The context menu without a right mouse button.
  (context-menu-mode 1)

  ;; Typing replaces the selection, like Android text fields.
  (delete-selection-mode 1)

  ;; Key hints for chords assembled through the modifier bar.
  (which-key-mode 1)

  ;; Finger selection: whole words, resumable, with an echo-area
  ;; preview of the line around point.
  (setq touch-screen-word-select t
        touch-screen-extend-selection t
        touch-screen-preview-select t
        touch-screen-delay 0.5)

  ;; The port intercepts C-SPC before the input method, so set-mark
  ;; works out of the box; C-; is the fallback for keyboards and
  ;; input methods that hide the chord.
  (define-key key-translation-map (kbd "C-;") (kbd "C-SPC"))

  ;; The agent tool bar inside journal buffers and their derivatives
  ;; (yeah-mode, yeah-service-ui-mode).
  (add-hook 'yeah-journal-mode-hook
            (lambda ()
              (setq-local tool-bar-map yeah-touch--tool-bar-map)))

  ;; Prompt composer: the system input method (swipe, voice,
  ;; prediction) and the keyboard raised at once.  The default
  ;; `text-conversion-style' is nil, which disables the input method
  ;; entirely, so composition buffers opt in explicitly.
  (add-hook 'yeah-compose-mode-hook
            (lambda ()
              (setq-local text-conversion-style t)
              (setq-local touch-screen-display-keyboard t))))

(provide 'yeah-touch)
;;; yeah-touch.el ends here
