
#!/bin/bash 

# script to install various tools (via yum mostly/only)
# to be called by Dockerfile 
# and future by Singularity def file


date            | tee    /_install_tool_sh_
echo "start"    | tee -a /_install_tool_sh_


#FROM alpine:latest

# Update repositories and install Nginx in a single layer
apk add --no-cache nginx

# Create a directory to run the Nginx PID file (required for Alpine)
mkdir -p /run/nginx



date            | tee -a /_install_tool_sh_
echo "end"      | tee -a /_install_tool_sh_


# vim: noexpandtab tabstop=4 paste
