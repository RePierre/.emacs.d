;;; init-emms.el --- Initialize emms -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:
(use-package emms
  :defer t
  :init
  (defvar-keymap rp/emms-radio-prefix-map
    :doc "Prefix map for EMMS radio stations."
    "l" #'rp/emms-radio)
  (defvar-keymap rp/emms-local-music-prefix-map
    :doc "Prefix map for playing local tracks using EMMS."
    "d" #'emms-play-directory-tree
    "f" #'emms-play-file
    "p" #'emms-play-playlist)
  (defvar-keymap rp/emms-prefix-map
    :doc "Prefix map for EMMS."
    "r" rp/emms-radio-prefix-map
    "l" rp/emms-local-music-prefix-map
    "p" #'emms-pause
    "s" #'emms-stop)
  :bind-keymap ("C-c e" . rp/emms-prefix-map)
  :config
  (unless (executable-find "vlc")
    (error "VLC is not installed or is not in Emacs' `exec-path'"))
  (require 'rp-emms-utils)
  (emms-all)
  (setq
   emms-player-list '(emms-player-vlc)
   emms-info-functions '(emms-info-native))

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
