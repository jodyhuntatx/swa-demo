# Secure Workload Access Demo

Prerequisites:
 - Docker
 - Ansible
 - Terraform

NOTE:
 - NEVER delete any terraform-created control plane objects manually.
 - ALWAYS use "terraform destroy".

1) Download server and agent binaries for your platform from:<br>
       https://github.com/Venafi/swa-design-partners/releases<br>
   Untar and move to the ./config directory as executables named swa_agent and swa_server.

2) Edit local.env:
   - SWA_DIR - the directory where you cloned/unzippd the swa-design-partners repo.
     - Example: SWA_DIR=~/Conjur/swa-design-partners
   - SSH_PUBKEY_FILE - the file in the ./build directory containing the pub key for SSH.
     - Example: SSH_PUBKEY_FILE=id_oshift.pub (copy the file into the .build directory)
   - SSH_PRIVKEY_FILE - the path to the private key corresponding to the pub key.
   - TLSPC_ENDPOINT - use "https://api.venafi.cloud" unless you're in EMEA or APJ
   - TF_VAR_apikey - your Venafi API key. Store in a local keyring to be safe.
   - TF_VAR_team_owner_email - your email address
   - TF_VAR_trust_domain_name - the name of your trust domain. All SVIDs will carry this name.
   - SWA_SERVER_HOSTNAME - should be swa-server. If you change it you'l need to update 
   - SWA_SERVER_PORT=2221
   You should be able to accept the default values for the rest of the env vars.

3) Edit /etc/hosts and add the names of your server and agent as aliases for 127.0.0.1
   - Example: 127.0.0.1	localhost swa-server swa-agent

4) Run: ./start.sh to build the server and agent containers. You will need to respond 'yes' when
   asked if you want to SSH into each one. This primes ssh access for Ansible.

5) Run: ./demo.sh to demonstrate attestation and SVID issuance.
