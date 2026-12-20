# Packer variables for CentOS Streams

vmid        = "1005"
vmname      = "centos"
vmdesc      = "CentOS Streams Base Template"
isourl      = "https://mirror.stream.centos.org/10-stream/BaseOS/x86_64/iso/CentOS-Stream-10-latest-x86_64-boot.iso"
isochecksum = "file:https://mirror.stream.centos.org/10-stream/BaseOS/x86_64/iso/CentOS-Stream-10-latest-x86_64-boot.iso.SHA256SUM"
isofile     = "centos.iso"
httpdir     = "./http/centos/"
bootwait    = "10s"
bootcmd     = [
  "<up><wait>e<wait>",
  "<down><down><end><wait>",
  " console=ttyS0 net.ifnames=0 ipv6.disable=1 inst.cmdline inst.ks=http://{{ .HTTPIP }}:{{ .HTTPPort }}/ks.cfg",
  "<wait><f10>"
]
provisioner = [
  # GRUB Configuration
  "cp -f /tmp/base/grub /etc/default/grub",
  "echo 'GRUB_CMDLINE_LINUX=\"console=ttyS0 net.ifnames=0 ipv6.disable=1 quiet\"' >> /etc/default/grub",
  "echo 'GRUB_DISTRIBUTOR=\"CentOS Streams\"' >> /etc/default/grub",
  "grub2-mkconfig -o /boot/grub2/grub.cfg",
  "grub2-mkconfig -o /boot/efi/EFI/centos/grub.cfg",
  # Package Configuration
  "cp -f /tmp/dnf.conf /etc/dnf/dnf.conf",
  "dnf remove dejavu-sans-fonts firewalld gdisk langpacks-en man-db polkit rsyslog sssd-client teamd vim-minimal xfsprogs -y",
  "dnf config-manager --set-enabled crb",
  "dnf config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo",
  "dnf config-manager --add-repo https://rpm.releases.hashicorp.com/RHEL/hashicorp.repo",
  "dnf install epel-release -y",
  "dnf install --nogpgcheck https://mirrors.rpmfusion.org/free/el/rpmfusion-free-release-$(rpm -E %rhel).noarch.rpm -y",
  "dnf install --nogpgcheck https://mirrors.rpmfusion.org/nonfree/el/rpmfusion-nonfree-release-$(rpm -E %rhel).noarch.rpm -y",
  "dnf update -y",
  "dnf install amd-ucode-firmware microcode_ctl cloud-init sudo -y",
  # SSH hardening
  "cp -f /tmp/base/sshd_config /etc/ssh/sshd_config",
  "cp -f /tmp/base/ssh-banner /etc/ssh/ssh-banner",
  # Foot term config
  "mkdir -p /usr/share/terminfo/f",
  "cp -f /tmp/base/foot /usr/share/terminfo/f/foot",
  "cp -f /tmp/base/foot-direct /usr/share/terminfo/f/foot-direct",
  # Enable Guest Agent
  "systemctl start qemu-guest-agent",
  "systemctl enable qemu-guest-agent",
  # Setup cloud-init
  "cp -f /tmp/base/99-pve.cfg /etc/cloud/cloud.cfg.d/99-pve.cfg",
  "cloud-init clean --logs",
  # Cleanup VM
  "dnf autoremove -y",
  "dnf clean all -y",
  "truncate -s 0 /etc/machine-id",
  "truncate -s 0 /etc/resolv.conf",
  "rm -f /var/lib/systemd/random-seed",
  "rm -rf /root/* /tmp/* /var/tmp/*",
  "sync",
  "passwd -l root"
]
