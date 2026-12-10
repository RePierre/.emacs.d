;;; init-emms.el --- Initialize emms -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:
(use-package emms
  :defer t
  :init
  (defvar-keymap rp/emms-radio-prefix-map
    :doc "Prefix map for EMMS radio stations."
    "l" #'rp/emms-radio)
  (defvar-keymap rp/emms-prefix-map
    :doc "Prefix map for EMMS."
    "r" rp/emms-radio-prefix-map
    "s" #'emms-stop)
  :bind-keymap ("C-c e" . rp/emms-prefix-map)
  :config
  (unless (executable-find "vlc")
    (error "VLC is not installed or is not in Emacs' `exec-path'"))

  (emms-all)
  (setq
   emms-player-list '(emms-player-vlc)
   emms-info-functions '(emms-info-native))

  (defcustom rp/emms-radio-stations
    '(("RauteMusik Club"
       . "https://www.radioguide.fm/listen/deutschland/club-by-rautemusik-rmfm.m3u")

      ("Extravaganza Radio"
       . "https://s3.radio.co/s1492c0564/low")

      ("Radio Suisse Classique"
       . "https://stream.srg-ssr.ch/m/rsc_fr/mp3_128")

      ("TechnoBase.FM"
       . "https://listen.technobase.fm/tunein-mp3")

      ("HardBase.FM"
       . "https://listen.hardbase.fm/tunein-mp3")

      ("TranceBase.FM"
       . "https://listen.trancebase.fm/tunein-mp3")

      ("Handsup FM"
       . "https://stream.laut.fm/handsupfm")

      ("Handsup 24"
       . "https://stream.laut.fm/hands-up24"))
    "List of Internet radio stations.")

  (defun rp/emms-radio()
    "Select and play an Internet radio stream using EMMS."
    (interactive)

    (unless (executable-find "vlc")
      (user-error "VLC is not installed or not in Emacs' `exec-path'"))

    (let* ((station
	    (completing-read "Radio station: "
                             (mapcar #'car rp/emms-radio-stations)
                             nil t))
           (url (alist-get station rp/emms-radio-stations
			   nil nil #'string=)))
      (emms-stop)
      (emms-play-url url))))

(provide 'init-emms)

;; Local Variables:
;; coding: utf-8
;; End:
;;; init-emms.el ends here
