#!/bin/bash

# Scan on network and output to XML
nmap -Pn -oX /tmp/output.xml 192.168.1.0/24

# Paths to XML files
xml_to_check="/tmp/output.xml"
known_xml="known-hosts.xml"

# Extract IPs from nmap output XML
ips_to_check=$(xmllint --xpath '//host/address/@addr' "$xml_to_check" 2>/dev/null | \
    grep -oP 'addr="\K[^"]+' | sort -u)

# Extract IPs from known hosts XML
known_ips=$(xmllint --xpath '//Host/Interface/IPAddress/text()' "$known_xml" 2>/dev/null | \
    tr ' ' '\n' | grep -v '^$' | sort -u)

# Save IPs to temp files
tmp_check=$(mktemp)
tmp_known=$(mktemp)
echo "$ips_to_check" > "$tmp_check"
echo "$known_ips" > "$tmp_known"

# Known IPs with hostnames
echo "Known IPs:"
comm -12 "$tmp_check" "$tmp_known" | while read -r ip; do
  # Lookup the Host name attribute for this IP
  hostname=$(xmllint --xpath "string(//Host[Interface/IPAddress='$ip']/@name)" "$known_xml")
  echo "  $ip  →  $hostname"
done

# Unknown IPs
echo -e "\nUnknown IPs:"
comm -23 "$tmp_check" "$tmp_known" | sed 's/^/  /'

# Clean up
rm "$tmp_check" "$tmp_known"
