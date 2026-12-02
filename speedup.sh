#!/bin/bash
INITRAMFS_CONF="/etc/initramfs-tools/update-initramfs.conf"
DPKG_TRIGGERS="/var/lib/dpkg/triggers/File"

if [ -e $INITRAMFS_CONF ]; then
    sudo sed -i 's/yes/no/g' $INITRAMFS_CONF
fi
# dracut (default since ubuntu 25.10) has no setting to disable
# updates: replace update-initramfs, called by package triggers,
# with no-op.
if [ ! -e $INITRAMFS_CONF ] && [ -e /usr/sbin/update-initramfs ]; then
    sudo dpkg-divert --local --rename \
        --divert /usr/sbin/update-initramfs.distrib \
        --add /usr/sbin/update-initramfs
    sudo ln -sf /bin/true /usr/sbin/update-initramfs
fi
sudo rm -f /var/lib/man-db/auto-update

if [ -e $DPKG_TRIGGERS ]; then
    sudo sed '/fontconfig/d' -i $DPKG_TRIGGERS
    sudo sed '/install-info/d' -i $DPKG_TRIGGERS
    sudo sed '/mime/d' -i $DPKG_TRIGGERS
    sudo sed '/hicolor-icon-theme/d' -i $DPKG_TRIGGERS
fi

echo "force-unsafe-io" | sudo tee -a /etc/dpkg/dpkg.cfg.d/force-unsafe-io

if [ -a /usr/bin/eatmydata ]; then
  echo "eatmydata available"
  echo -e '#!/bin/sh\nexec eatmydata /usr/bin/dpkg $@' | sudo tee /usr/local/bin/dpkg && sudo chmod +x /usr/local/bin/dpkg
  echo -e '#!/bin/sh\nexec eatmydata /usr/bin/apt $@' | sudo tee /usr/local/bin/apt && sudo chmod +x /usr/local/bin/apt
  echo -e '#!/bin/sh\nexec eatmydata /usr/bin/apt-get $@' | sudo tee /usr/local/bin/apt-get && sudo chmod +x /usr/local/bin/apt-get
fi
sudo dpkg -i dist/pixz_*.deb dist/dpkg_*.deb
