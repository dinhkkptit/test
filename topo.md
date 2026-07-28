flowchart TB

%% ==========================
%% Internet
%% ==========================

Internet((Internet))

%% ==========================
%% HQ
%% ==========================

subgraph HQ["Head Office (Current)"]

FW["Firewall / Gateway<br/>(Model TBD)"]

CORE["Core Switch"]

ACCESS["Access Switches"]

WIFI["Wi-Fi APs"]

USERS["Users / PCs / Printers"]

SERVER["Local Servers<br/>(To Verify)"]

NAS["Synology NAS<br/>(To Verify)"]

FW --> CORE
CORE --> ACCESS
ACCESS --> USERS
ACCESS --> WIFI
CORE --> SERVER
CORE --> NAS

end

Internet --> FW

%% ==========================
%% Branches
%% ==========================

subgraph BR1["Branch 1"]
B1FW["Firewall"]
B1SW["Switch"]
B1PC["Users"]
B1FW --> B1SW --> B1PC
end

subgraph BR2["Branch 2"]
B2FW["Firewall"]
B2SW["Switch"]
B2PC["Users"]
B2FW --> B2SW --> B2PC
end

subgraph BR3["Branch 3"]
B3FW["Firewall"]
B3SW["Switch"]
B3PC["Users"]
B3FW --> B3SW --> B3PC
end

subgraph BR4["Branch 4"]
B4FW["Firewall"]
B4SW["Switch"]
B4PC["Users"]
B4FW --> B4SW --> B4PC
end

subgraph BR5["Branch 5"]
B5FW["Firewall"]
B5SW["Switch"]
B5PC["Users"]
B5FW --> B5SW --> B5PC
end

FW -. Site-to-Site VPN .-> B1FW
FW -. Site-to-Site VPN .-> B2FW
FW -. Site-to-Site VPN .-> B3FW
FW -. Site-to-Site VPN .-> B4FW
FW -. Site-to-Site VPN .-> B5FW

%% ==========================
%% AWS
%% ==========================

subgraph AWS["AWS Cloud (Current)"]

subgraph VPC["Production VPC"]

ALB["Application Load Balancer"]

subgraph PUB["Public Subnets"]
BASTION["Bastion Host"]
end

subgraph PRIV["Private Subnets"]

subgraph EKS["Amazon EKS"]

NODE1["Worker Node A"]

NODE2["Worker Node B"]

PODS["Application Pods"]

NODE1 --> PODS
NODE2 --> PODS

end

end

S3["Amazon S3 (~67 TB)"]

CW["CloudWatch"]

BACKUP["AWS Backup"]

ALB --> EKS

EKS --> S3

EKS --> CW

BACKUP --> S3

end

Internet --> ALB

%% ==========================
%% Connectivity
%% ==========================

HQ -->|"VPN / Internet"| AWS

%% ==========================
%% Notes
%% ==========================

classDef verify fill:#FFF3CD,stroke:#C09853,color:#000;

class SERVER,NAS,FW verify;
