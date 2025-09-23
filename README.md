# My ETL Pipeline Project Using Docker

This project details the process of building a robust and automated ETL pipeline for ingesting data into a PostgreSQL database. It covers the entire development lifecycle, from local setup to containerized deployment with Docker. 

![Pipeline Architecture](./docs/ETL-Pipeline-Docker-Architecture.png)

---

## Features

- **Modular ETL Pipeline**: The core logic is structured into distinct, reusable functions for the Extract, Transform, and Load stages.  
- **Local Development First**: The project follows a "local-first" development approach, ensuring functionality with a Conda virtual environment before moving to containerization.  
- **Secure Configuration Management**: Connection credentials are handled securely via environment variables, loaded from an `env.sh` script and accessed through a centralized `config.py` file.  
- **Automated Docker Deployment**: A comprehensive bash script orchestrates the entire Docker environment, managing the network, a PostgreSQL database container, and the Python ETL container.  
- **PostgreSQL Integration**: Data is loaded into a PostgreSQL database, with the pipeline automatically creating the target schema if it doesn't exist.  
- **Robust Error Handling**: The pipeline is built with try/except blocks for graceful failure and informative logging.  

---

## How I Built This Project

### 1. Setting Up the Foundation
I began by creating a new work directory for my project and initializing it with git to track all my progress. My goal was to build and test the pipeline locally first, ensuring all logic was sound before containerizing it.

- **Conda Virtual Environment**: To manage dependencies in an isolated environment, I created and activated a Conda virtual environment.  
- **.gitignore**: I created a `.gitignore` file to prevent unnecessary files like local environment settings (`.env`, `Raw/` folder) and temporary files from being committed to the repository.  
- **requirements.txt**: After installing all necessary libraries (e.g., `pandas`, `sqlalchemy`, `requests`), I generated a `requirements.txt` file to capture the exact dependencies.  

---

## 2. Crafting the ETL Code  

To keep my code clean and maintainable, I separated my configuration from the main logic.  

- **env.sh**: I created an `env.sh` script to store all my sensitive connection credentials as environment variables. This file can be sourced into the terminal environment by running:  
  ```bash
  source ./env.sh
  ```

  - **config.py**: A `config.py` file was created to centralize access to these environment variables and other key configurations, such as the source URL and database connection details.  

- **etl_pipeline.py**: This is the heart of the project, where I developed the core ETL logic.  

  - **Modular Functions**: I wrote separate functions for each stage of the ETL process to keep the code modular and easy to understand.  

  - **get_source_data()**:  
    This function handles the download. I first checked for and created a `Raw` folder if it didn't exist. Using `requests` with `stream=True` and reading the response in chunks of 8192 bytes ensured efficient handling of files of any size. A `try/except` block was included for robust error handling.  

  - **transform_data()**:  
    In this function, I performed all data cleaning and transformation steps. I specifically selected the `year`, `Value`, `Units`, and `variable_code` columns and renamed some for consistency.  

  - **load_data()**:  
    This function loads the processed DataFrame into the PostgreSQL database. I used sqlalchemy`create_engine` and included logic to create the target schema (`dev`) if it didn't already exist. The data loading was handled by `df.to_sql`, which uses a database connection to write the data.  

  - **run_etl_pipeline()**:  
    A main function was created to orchestrate the execution of the entire pipeline, ensuring the steps run in the correct order.  

---

## 3. Containerizing with Docker  

Once the pipeline was working flawlessly in my local environment, I moved to containerization to ensure portability and reproducibility.  

- **Dockerfile**:  
  I created a `Dockerfile` to build an image for my Python ETL application. I optimized the build process by installing dependencies first to leverage Docker's build cache. The `CMD` instruction was set to execute the ETL script upon container startup.  

- **PostgreSQL Container**:  
  I decided to run a separate PostgreSQL container using its official image from Docker Hub. This keeps the database and application services isolated.  

- **run_etl.sh**:  
  To automate the deployment of both containers, I wrote a bash script.  

  - **Docker Network**:  
    The script first ensures a shared network (`etl_network`) is created to allow the containers to communicate.  

  - **Database Service**:  
    It includes functions to start and check the status of the PostgreSQL container, waiting until the database is ready before proceeding.  

  - **Application Service**:  
    It builds the Python application image and then runs the ETL container, linking it to the PostgreSQL database on the shared network.  

  - **Automation**:  
    The script was designed to be executed with:  
    ```bash
    ./run_etl.sh
    ```
    handling all orchestration steps automatically.  

---

## 4. Final Testing  

After setting up the Docker environment, I made sure my Docker Desktop application was running. I then sourced my `env.sh` and ran the bash script.  

The script successfully executed, demonstrating a complete and automated ETL process from a remote data source into a local, containerized PostgreSQL database.  

