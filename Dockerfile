FROM python:3.10-slim

# Install bash for the execution of bash scripts
RUN apt-get update && apt-get install -y bash

# Set the working directory inside the container
WORKDIR /app

# Copy only the requirements file first to leverage build cache
COPY requirements.txt .

# Install dependencies without using the cache to reduce image size
RUN pip install --no-cache-dir -r requirements.txt

# Copy the rest of our application code into the container
COPY . .

# Set the command to run the ETL pipeline script at entrypoint
CMD ["python", "etl_pipeline.py"]
