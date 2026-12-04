{{- /* chezmoi:modify-template */ -}}
{{- if not (regexMatch `(?m)^[ \t]*(require\("plugins\.rex-navigation"\)[ \t]*\r?$|name[ \t]*=[ \t]*["']navigate_window["'])` .chezmoi.stdin) -}}
{{ printf "%s\n" `require("plugins.rex-navigation")` }}
{{- end -}}
{{- if not (regexMatch `(?m)^[ \t]*require\("plugins\.rex-program-resume"\)\.setup\(\)[ \t]*\r?$` .chezmoi.stdin) -}}
{{ printf "%s\n" `require("plugins.rex-program-resume").setup()` }}
{{- end -}}
{{- /* The Mac handles Cmd+J even in remote panes. */ -}}
{{- if and (eq .chezmoi.os "darwin") (not (regexMatch `(?m)^[ \t]*require\("plugins\.rex-next-attention"\)\.setup\(\)[ \t]*\r?$` .chezmoi.stdin)) -}}
{{ printf "%s\n" `require("plugins.rex-next-attention").setup()` }}
{{- end -}}
{{- .chezmoi.stdin -}}
{{- /* Keep Cmd+/ available to other applications on the Mac. */ -}}
{{- if and (eq .chezmoi.os "darwin") (not (regexMatch `(?m)^[ \t]*rex\.unbind\("cmd\+/"\)[ \t]*\r?$` .chezmoi.stdin)) -}}
{{- if and .chezmoi.stdin (not (hasSuffix "\n" .chezmoi.stdin)) -}}
{{ printf "\n" }}
{{- end -}}
{{ printf "%s\n" `rex.unbind("cmd+/")` }}
{{- end -}}
