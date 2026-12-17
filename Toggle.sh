if /usr/bin/pkill -TERM -U "$(id -u)" -x HBGuardLite; then
  echo "已请求关闭防误触"
else
  /usr/bin/open "$HOME/Applications/ClickGuardLite.app"
fi
