Vagrant.configure("2") do |config|
  config.vm.box = "debian/bookworm64"
  config.vm.hostname = "gabriel.caio"
  config.vm.network "private_network", ip: "192.168.56.154"

  # Geração de chaves SSH desativada (mantém a chave insegura padrão do Vagrant)
  config.ssh.insert_key = false

  config.vm.provider "virtualbox" do |vb|
    vb.memory = 1024
    vb.check_guest_additions = false # verificação de guest additions desabilitada
  end

  # Instala o Ansible dentro da VM e executa o playbook
  config.vm.provision "ansible_local" do |ansible|
    ansible.playbook = "playbook_ansible.yml"
  end
end
