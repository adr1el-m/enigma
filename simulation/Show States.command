#!/bin/bash
# Read live MPLAB X debugger output. All state numbers come from RAM.
set -eo pipefail
cd "$(dirname "$0")"
echo "Starting MPLAB X Simulator. Loading Enigma4.hex ..."
echo "Watch RAM 0x14 for STATE. RB5 is ENTER. Read the five output bits from RB4 to RB0."
/Applications/microchip/mplabx/v5.35/mplab_platform/bin/mdb.sh AllStates.txt 2>&1 | awk '
BEGIN {
 split("Arm Ready Confirm Validate Step Forward Reflect Reverse Display Reject",labels)
 split("0 1 2 1 2 3 9 0 1 2 3 4 5 6 7 8 0 1",expected)
 split("0 0 32 0 32 32 160 0 0 32 32 32 32 32 32 112 0 0",ports)
}
/address:0x/ {split($0,p,"address:"); pc=p[2]}
/^x \/1bx 0x14/ {reading=1;next}
reading && /^[0-9a-fA-F][0-9a-fA-F][[:space:]]*$/ {s=$1;reading=0;next}
/^PORTB=/ {
 b=substr($0,7)+0
 if(++n==1)print "\nReset and early release"
 if(n==5)print "\nInvalid code 11111"
 if(n==10)print "\nC 00010 after rejection"
 if(s=="" || s !~ /^0[0-9]$/ || s+0!=expected[n] || b!=ports[n])bad=1
 bits=""
 for(i=16;i>=1;i/=2)bits=bits (int(b/i)%2)
 printf "STATE %s   %-9s PC %-6s ENTER %d   VALID %d   ERROR %d   %s\n",s,labels[s+1],pc,int(b/32)%2,int(b/64)%2,int(b/128)%2,bits
 s="";fflush()
}
END {
 if(n!=18 || bad){print "Trace incomplete or unexpected. Run mdb.sh AllStates.txt for details.";exit 1}
 print "\nPASS    18 checkpoints across all 10 states and both LED paths."
}'
