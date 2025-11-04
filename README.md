An automation program that automatically provisions backend resources in AWS. The stack used is Lambda and Aurora Serverless.


Instructions for use:

1. Add code for your lambda functions and deployment Terraform code for these functions. Put these lambda functions in private_subnet. 
2. Change config_lambda.go in lambda_code/mySQL_config_code/ to setup the mySQL db any way you like
3. Create a [FILENAME].auto.tfvars file(for automatic apply during terraform apply) or a [FILENAME].tfvars file (use terraform apply -var-file="[FILEPATH]")
4. The tfvars file should follow this format with your own usernames and passwords:

![Screenshot 2025-08-25 at 12 36 01 PM Small](https://github.com/user-attachments/assets/ef89f393-0300-49fc-901d-01e4ed776992)
