Vagrant.configure("2") do |config|

  config.vm.boot_timeout = 300

  config.vm.define "test_monitoring_stack"
  config.vm.box = "rockylinux/9"
  config.vm.network "private_network", ip: "192.168.56.10"

  config.vm.provider "virtualbox" do |vb|
    vb.name = "test_monitoring_stack"
    vb.memory = 4096
    vb.cpus = 2
  end

  # --- Use an external shell script for provisioning ---
  config.vm.provision "shell", path: "create_users.sh", privileged: true

  # Disable shared folder to avoid Guest Additions errors
  config.vm.synced_folder ".", "/vagrant", disabled: true

  # --- Install Nginx ---
  config.vm.provision "shell", path: "install_nginx.sh", privileged: true

  # --- Install Grafana ---
  #config.vm.provision "shell", path: "install_grafana.sh", privileged: true

  # --- Install Prometheus ---
  config.vm.provision "shell", path: "install_prometheus.sh", privileged: true

  # --- Install Grafana ---
  config.vm.provision "shell", path: "install_grafana.sh", privileged: true

  # Forward host ports to guest for testing
  config.vm.network "forwarded_port", guest: 80, host: 8088     # Nginx
  config.vm.network "forwarded_port", guest: 9090, host: 9090   # Prometheus
  config.vm.network "forwarded_port", guest: 3000, host: 3000   # Grafana

end
