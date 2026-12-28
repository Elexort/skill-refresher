# the terminal goes on editing the line itself; Esc is made a second end of the line
nl='
' esc=$(printf '\033')
ask_line() {   # sets answer; 1: Esc
    kept=$(stty -g < /dev/tty); stty eol "$esc" < /dev/tty; answer=
    while :; do
        got=$(dd bs=4096 count=1 2>/dev/null < /dev/tty; echo x); got=${got%x}
        case $got in
            *"$nl") answer=$answer${got%"$nl"}; back=; break ;;
            *"$esc") stty -icanon min 0 time 1 < /dev/tty; rest=$(dd bs=64 count=1 2>/dev/null < /dev/tty; echo x); stty icanon eol "$esc" < /dev/tty
                [ "$rest" = x ] || { answer=$answer${got%"$esc"}; continue; }   # an arrow or the like
                back=1; break ;;
            *) back=1; break ;;   # the end of the input
        esac
    done
    stty "$kept" < /dev/tty; [ ! "$back" ]
}
for i in 1 2 3 4 5; do printf '> ' > /dev/tty; if ask_line; then echo "$i [$answer]"; else echo; echo "$i back"; fi; done
