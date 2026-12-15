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
    live-server
    gdb
    delve
    python313Packages.debugpy
    vscode-extensions.vadimcn.vscode-lldb
  ];
  home.sessionVariables.CODELLDB = "${pkgs.vscode-extensions.vadimcn.vscode-lldb}/share/vscode/extensions/vadimcn.vscode-lldb/adapter/codelldb";
}
