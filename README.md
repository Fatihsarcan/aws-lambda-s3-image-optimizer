# aws-lambda-s3-image-optimizer

This project is a fully automated serverless architecture example that detects images uploaded to AWS S3 and automatically reduces their size by 50% using the Pillow library.

It demonstrates Infrastructure as Code (IaC) using Terraform and an event-driven workflow powered by AWS Lambda.
Architecture Features
Infrastructure as Code (IaC): All AWS resources (S3, IAM, Lambda) are managed using Terraform.

Event-Driven: The system runs in real time using the S3 ObjectCreated trigger.

Serverless: No server management is required; you only pay when execution happens.

Scalable: Thanks to AWS Lambda, it can process hundreds of images simultaneously.

🚀 Technologies Used
Language: Python 3.9
Infrastructure: Terraform
AWS Services: Lambda, S3, IAM, CloudWatch
Libraries: Pillow (PIL), Boto3

📂 Project Structure
main.tf: Defines AWS resources such as S3 buckets, IAM roles, and Lambda configuration.

lambda_function.py: Contains the image processing logic written in Python.

Layers (Klayers): Lambda layer integration for the Pillow library.

⚙️ Setup and Deployment

Initialize Terraform:

terraform init

Create the infrastructure on AWS:

terraform apply

Upload an image to the proje-raw-images bucket and check the proje-optimized-images bucket!
you might want to look :
<img width="1896" height="143" alt="Ekran görüntüsü 2026-05-13 173357" src="https://github.com/user-attachments/assets/b3a3b6c5-3789-44de-9bc0-3d4a2a807079" />
<img width="1849" height="111" alt="Ekran görüntüsü 2026-05-13 173343" src="https://github.com/user-attachments/assets/eb4558db-aa7f-4942-89d9-62c88412f26c" />
