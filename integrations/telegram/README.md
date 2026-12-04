# Telegram integration

Forwards Wazuh alerts of level >= 8 to a Telegram chat. Token and chat ID come from environment variables and never appear in the repo. The forwarder is adapted from a community example.

Message content: agent name and IP, level, rule ID, description, source IP (Linux `srcip` or Windows `ipAddress` when present), location, timestamp.

## Setup

1. Create a bot with @BotFather and note the token. Get the chat ID by messaging the bot and calling `getUpdates`.
2. Install on the Wazuh server:
   ```bash
   sudo cp custom-telegram custom-telegram.py /var/ossec/integrations/
   sudo chown root:wazuh /var/ossec/integrations/custom-telegram /var/ossec/integrations/custom-telegram.py
   sudo chmod 750 /var/ossec/integrations/custom-telegram /var/ossec/integrations/custom-telegram.py
   sudo apt install -y python3-requests
   ```
3. Store the credentials outside the repo:
   ```bash
   sudo install -m 600 -o root -g root telegram.env.example /etc/wazuh-telegram.env
   sudo nano /etc/wazuh-telegram.env
   ```
4. Expose them to the manager service:
   ```bash
   sudo mkdir -p /etc/systemd/system/wazuh-manager.service.d
   printf '[Service]\nEnvironmentFile=/etc/wazuh-telegram.env\n' | sudo tee /etc/systemd/system/wazuh-manager.service.d/telegram.conf
   sudo systemctl daemon-reload
   ```
5. Add the `<integration>` block from `configs/wazuh-manager/ossec-snippets.xml` to `/var/ossec/etc/ossec.conf` and `sudo systemctl restart wazuh-manager`.
6. Logs: `/var/ossec/logs/integrations.log`.

If nothing arrives, check that the manager's child processes inherit the service environment (this drop-in was not tested on a live manager). Avoid putting the token in `ossec.conf` (`hook_url` / `api_key`).

## Test

```bash
export TELEGRAM_BOT_TOKEN='...' TELEGRAM_CHAT_ID='...'
python3 custom-telegram.py sample-alert.json
```

## Security notes

- Revoke the token in BotFather (`/revoke`) if it ever lands in a screenshot, chat or commit.
- Alerts contain hostnames, usernames and IPs: use a private chat.
- The script never prints the request URL, which contains the token.
- Noisy rules can flood the chat: raise the level or add `<rule_id>` filters to the `<integration>` block.
