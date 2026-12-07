#!/bin/bash

jamfpro_user=SOA_api_RecoveryLock
jamfpro_password="Ton Exist To Learn Coffee 3"






jamfpro_url="https://jamfprots.ts.vcu.edu"

# Use user account's username and password credentials with Basic Authorization to request a bearer token.

if [[ $(/usr/bin/sw_vers -productVersion | awk -F . '{print $1}') -lt 12 ]]; then
   api_token=$(/usr/bin/curl -X POST --silent -u "${jamfpro_user}:${jamfpro_password}" "${jamfpro_url}/api/v1/auth/token" | python -c 'import sys, json; print json.load(sys.stdin)["token"]')
else
   api_token=$(/usr/bin/curl -X POST --silent -u "${jamfpro_user}:${jamfpro_password}" "${jamfpro_url}/api/v1/auth/token" | plutil -extract token raw -)
fi


echo $api_token





jps="https://jamfprots.ts.vcu.edu"

#echo $jps
therURL=$jps/uapi/auth/tokens
#echo $therURL

#uapi_token=$(curl -s -H "Content-Type: application/json" -H "Authorization: Basic ${creds}" -X POST "$therURL" | jq -r '.token')

#echo $uapi_token
#echo "enter the serial number for the computer you want the management id for"
#read theSerial
theSerial=`ioreg -l | grep IOPlatformSerialNumber | awk '{print $4}' | cut -d \" -f 2`


theSerial=`ioreg -l | grep IOPlatformSerialNumber | awk '{print $4}' | cut -d \" -f 2`

Computer_Info=$(curl -s -H "Authorization: Bearer $api_token" -H "accept: application/json" "${jamfpro_url}/api/v1/computers-inventory?section=GENERAL&filter=hardware.serialNumber%3D%3D$theSerial")

managementID=$(echo "$Computer_Info" | awk -F'"managementId" : "' '{print $2}' | awk -F'"' '{print $1}' | tr -d '\n\r ')
#echo $managementID

# 4. Send the Set Recovery Lock MDM Command
Response_Code=$(curl -s -o /dev/null -w "%{http_code}" "${jamfpro_url}/api/v2/mdm/commands" \
    -H "accept: application/json" \
    -H "Authorization: Bearer $api_token" \
    -H "Content-Type: application/json" \
    -X POST \
    -d "{\"clientData\":[{\"managementId\":\"$managementID\",\"clientType\":\"COMPUTER\"}],\"commandData\":{\"commandType\":\"SET_RECOVERY_LOCK\",\"newPassword\":\"h7ex5uhl\"}}")

if [ "$Response_Code" = "201" ] || [ "$Response_Code" = "202" ]; then
    echo "Successfully sent Recovery Lock command to $SerialNumber."
else
    echo "Failed to send command. HTTP Response: $Response_Code"
fi
        
#echo $Response_Code

#curl -X POST "https://jamfprots.ts.vcu.edu/api/v2/mdm/commands" -H  "accept: application/json" -H  "Authorization: Bearer $api_token" -H  "Content-Type: application/json" -d "{\"clientData\":[{\"managementId\":\"$managementID\",\"clientType\":\"COMPUTER\"}],\"commandData\":{\"commandType\":\"SET_RECOVERY_LOCK\",\"newPassword\":\"h7ex5uhl\"}}"


/usr/bin/curl -s -k "${jamfpro_url}/api/v1/auth/invalidate-token" -H "Authorization: Bearer $api_token" -X POST

exit 0