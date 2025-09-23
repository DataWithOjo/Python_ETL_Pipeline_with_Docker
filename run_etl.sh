#!/bin/bash

# This ensures the script fails immediately if something goes wrong
set -e

# Load environment variables from env.sh
source env.sh

# Set Variables
python_image_name="python_etl_image"
python_container_name="python_etl_runner"
db_container_name="postgres_db"
network_name="etl_network"

# This function starts or resumes the database container, otherwise creates a new container
start_db() {
    echo "Starting PostgreSQL database container"

    # Check if container with the same name is already running
    if [ "$(docker ps -q -f name=$db_container_name)" ]; then
        echo "postgreSQL container '$db_container_name' is already running"
    
    # Checks if a container exits but is not running. If so, start it
    elif [ "$(docker ps -aq -f name=$db_container_name)" ]; then
        echo "Starting stopped container '$db_container_name'"
        docker start "$db_container_name"
    
    # Otherwise, create and run a new container
    else
        echo "Created and running new PostgreSQL container '$db_container_name'"
        docker run -d \
            -p 5432:5432 \
            --name "$db_container_name" \
            --network "$network_name" \
            -e POSTGRES_USER="$db_user" \
            -e POSTGRES_PASSWORD="$db_password" \
            -e POSTGRES_DB="$db_name" \
            postgres:15
    fi 

    # Wait for the Postgres_db to be ready
    echo "Waiting for postgreSQL to be available"
    until docker exec "$db_container_name" pg_isready -U "$db_user" >/dev/null 2>&1; do 
        echo -n "." 
        sleep 1
    done 
    echo -e "\n'$db_container_name' is ready!"
}

# This function to run the ETL pipeline container
start_python_container() {
    echo "Building Docker image for the ETL pipeline"
    docker build -t "$python_image_name" .

    echo "Running the ETL pipeline container"
    docker run --rm \
        --name "$python_container_name" \
        --network "$network_name" \
        -e db_user="$db_user" \
        -e db_password="$db_password" \
        -e db_name="$db_name" \
        -e schema_name="$schema_name" \
        -e db_host="$db_container_name" \
        -e db_port="$db_port" \
        "$python_image_name"
    
    echo "ETL pipeline process finished"
}

# Create network if it doesn't exist
docker network inspect "$network_name" >/dev/null 2>&1 || \
    docker network create "$network_name"

# Start the database container
start_db

# Run the ETL pipeline
start_python_container

echo "All process executed successfully"
