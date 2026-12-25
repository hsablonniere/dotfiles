function lid-toggle --description "Toggle suspend on lid close (off = the laptop locks but keeps running with the lid closed)"
  set -l unit lid-awake

  if systemctl --user --quiet is-active $unit
    systemctl --user stop $unit
    or return 1
    echo "Lid closed: lock and suspend (default)"
  else
    # Runs as a user service, so it survives closing the terminal but not a logout or a reboot
    systemd-run --user --quiet --collect --unit=$unit \
      systemd-inhibit --what=handle-lid-switch --who=lid-toggle --why="Keep running with the lid closed" \
      ~/dotfiles/scripts/lid-lock.sh
    or return 1
    echo "Lid closed: lock and keep running"
  end
end
