# Process notebook

# Create training image
using Dockerfile to build image about training 

# Create container and make function from localhost and create virtue env
docker run --gpus all -v /C/Users/tianz/Desktop/USYD/program_file:/app/ -p 8765:8765 -it program_file:latest
conda create 
conda activate