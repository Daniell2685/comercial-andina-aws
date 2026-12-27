# Complemento para MiniStack: crea la EC2 FUERA del stack (registro simulado)
export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=us-east-1 AWS_PAGER="" MSYS_NO_PATHCONV=1
ms() { aws --endpoint-url=http://localhost:4566 "$@"; }
id() { ms cloudformation describe-stack-resource --stack-name andina --logical-resource-id $1 --query StackResourceDetail.PhysicalResourceId --output text | tr -d '\r'; }
SUB=$(id PrivateSubnetA); SG=$(id AdminSecurityGroup)
ms ec2 run-instances --image-id ami-0c02fb55956c7d316 --instance-type t3.micro --subnet-id $SUB --security-group-ids $SG --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=andina-admin}]' --query "Instances[].[InstanceId,State.Name,InstanceType,SubnetId]" --output table
