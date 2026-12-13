# monitoring: systemd metrics for Prometheus

Set up the [Prometheus **systemd_exporter**](https://github.com/prometheus-community/systemd_exporter) on any Linux host in one command. Prometheus can then scrape the state, restarts and resource usage of every systemd unit (services, timers, sockets).

![Prometheus](https://img.shields.io/badge/Prometheus-E6522C?logo=prometheus&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-FCC624?logo=linux&logoColor=black)
![Bash](https://img.shields.io/badge/Bash-4EAA25?logo=gnubash&logoColor=white)

## 📦 What's here

| File | Purpose |
| --- | --- |
| [`install-systemd-exporter.sh`](./install-systemd-exporter.sh) | Downloads the official release (amd64/arm64), installs it to `/usr/local/bin`, creates a `systemd_exporter` system user, and enables the service |
| [`systemd_exporter.service`](./systemd_exporter.service) | systemd unit that runs the exporter on port `9558` |
| `systemd_exporter`, `Blu_Systemd` | Prebuilt upstream binary (v0.6.0, linux-amd64), kept for offline installs |

## 🚀 Install

```bash
git clone https://github.com/pranaysamudrala/monitoring.git
cd monitoring
sudo ./install-systemd-exporter.sh          # or: sudo ./install-systemd-exporter.sh 0.6.0
curl -s localhost:9558/metrics | head
```

## 📈 Prometheus scrape config

```yaml
scrape_configs:
  - job_name: systemd
    static_configs:
      - targets: ["<host>:9558"]
```

## 🔍 Useful queries

```promql
# Units that are currently failed
systemd_unit_state{state="failed"} == 1

# Services that restarted in the last hour
increase(systemd_service_restart_total[1h]) > 0
```

## 📝 Credits

The exporter is built by the [Prometheus community](https://github.com/prometheus-community/systemd_exporter) under the Apache 2.0 license. This repo packages the install and service setup.
