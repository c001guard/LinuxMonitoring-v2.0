# Linux Automation, Logging and Monitoring Lab

## Overview

This repository contains a practical Linux lab focused on automation, filesystem operations, log generation, parsing, and infrastructure monitoring.

The project simulates real-world operational workflows such as preparing environments, generating disk load, performing cleanup after incidents, analyzing logs, and validating monitoring systems under stress.

---

## Tech Stack

Language: Bash  
Platform: Linux (Ubuntu Server recommended)  
Web Server: Nginx  
Monitoring: Prometheus, Grafana, Node Exporter  
Log Analytics: GoAccess, awk  
Load Testing: stress, iperf3  

---

## Repository Structure

README.md  
src/ — bash scripts  
configs/ — service configurations  
logs/ — generated logs  
dashboards/ — Grafana dashboards  

---

## Part 1 — File Generator

Goal: create a directory structure with controlled naming and file sizes.

Parameters:

1. Absolute path  
2. Number of subfolders  
3. Letters for folder names (up to 7 characters)  
4. Number of files per folder  
5. Letters for file name and extension  
6. File size in KB (not more than 100)

Requirements:

- Names must use only the provided letters  
- Every letter must appear at least once  
- Minimum name length is 4 characters plus the DDMMYY date  
- Letter order must be preserved  
- The script stops when only 1GB of free space remains on the root partition  
- A log file is generated containing full path, creation date, and file size  

Skills gained:

- filesystem automation  
- disk safety checks  
- structured logging  

---

## Part 2 — Filesystem Clogging

Goal: simulate heavy disk usage by creating folders and files across the filesystem.

Parameters:

1. Letters for folder names  
2. Letters for file name and extension  
3. File size in MB (not more than 100)

Requirements:

- Paths containing "bin" or "sbin" must be excluded  
- Up to 100 folders may be created  
- Each folder contains a random number of files  
- Minimum name length is 5 characters plus the DDMMYY date  
- Script stops when free disk space reaches 1GB  
- A detailed log file is created  

At completion the script outputs:

- start time  
- end time  
- total execution time  

Skills gained:

- workload generation  
- runtime tracking  
- resource control  

---

## Part 3 — Filesystem Cleanup Tool

Goal: safely remove files created during testing.

Cleanup modes:

1 — delete using the log file  
2 — delete by creation time range  
3 — delete using a filename mask  

When deleting by time, the user specifies start and end timestamps with minute precision.

Skills gained:

- operational recovery  
- safe deletion strategies  
- incident-style cleanup  

---

## Part 4 — Nginx Log Generator

Goal: generate realistic nginx logs in combined format.

Requirements:

- Generate 5 log files (one per day)  
- Each file contains 100–1000 entries  
- Randomize:
  - valid IPv4 addresses  
  - HTTP response codes  
  - request methods  
  - timestamps in ascending order  
  - request URLs  
  - user agents  

The script must include comments explaining the response codes.

Skills gained:

- synthetic log generation  
- realistic traffic modeling  

---

## Part 5 — Log Parsing with awk

Goal: analyze nginx logs using standard Unix tools.

Modes:

1 — output all entries sorted by response code  
2 — output all unique IP addresses  
3 — output requests with client or server errors  
4 — output unique IPs among error requests  

Skills gained:

- high-speed text parsing  
- filtering large datasets  
- pipeline design  

---

## Part 6 — GoAccess

Goal: visualize logs using a web interface.

Tasks:

- install GoAccess  
- generate interactive reports  
- open the local web UI  

Skills gained:

- production-grade log visualization  

---

## Part 7 — Prometheus and Grafana

Goal: deploy a monitoring stack and observe system behavior under load.

Dashboard metrics:

- CPU usage  
- available RAM  
- free disk space  
- disk I/O operations  

Run stress testing to validate metrics visibility.

Skills gained:

- infrastructure monitoring  
- metrics interpretation  
- performance validation  

---

## Part 8 — Ready-Made Grafana Dashboard

Goal: use the official Node Exporter dashboard.

Tasks:

- import dashboard from Grafana Labs  
- repeat load tests  
- launch an additional virtual machine  
- generate network traffic using iperf3  
- observe network utilization  

Skills gained:

- multi-host monitoring  
- dashboard integration  

---

## Part 9 — Custom Metrics Exporter (Bonus)

Goal: build a lightweight exporter that provides system metrics in Prometheus format via nginx.

Requirements:

- collect CPU, RAM, and disk metrics  
- expose them through an HTTP endpoint  
- refresh no more often than every 3 seconds  
- configure Prometheus to scrape the endpoint  

Skills gained:

- exporter design  
- observability internals  
- metrics pipelines  

---

## What This Project Demonstrates

- advanced Bash automation  
- filesystem analytics  
- incident recovery tooling  
- log generation and parsing  
- production-style monitoring  
- infrastructure-level thinking  

---

## Safety Notice

These scripts may consume large amounts of disk space.

Execution automatically stops when approximately 1GB of free space remains.

Never commit virtual machine images or large binary artifacts to Git.

---

