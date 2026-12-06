{ pkgs, ... }:

{
  home.packages = with pkgs; [
    tcpdump
    nmap
    anydesk
    dig
    tealdeer
    postgresql
    terraform
    ansible
    trivy
    kubectl
    kubernetes
    kubernetes-helm
    kind
    nginx
    prometheus
    terraform

  ];
}
