# Complemento para MiniStack: crea NAT y ruta privada FUERA del stack
export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=us-east-1 AWS_PAGER="" MSYS_NO_PATHCONV=1
ms() { aws --endpoint-url=http://localhost:4566 "$@"; }
id() { ms cloudformation describe-stack-resource --stack-name andina --logical-resource-id $1 --query StackResourceDetail.PhysicalResourceId --output text | tr -d '\r'; }
SUB=$(id PublicSubnetA); RT=$(id PrivateRouteTable)
EIP=$(ms ec2 allocate-address --domain vpc --query AllocationId --output text | tr -d '\r')
NAT=$(ms ec2 create-nat-gateway --subnet-id $SUB --allocation-id $EIP --query NatGateway.NatGatewayId --output text | tr -d '\r')
ms ec2 create-route --route-table-id $RT --destination-cidr-block 0.0.0.0/0 --nat-gateway-id $NAT
ms ec2 describe-nat-gateways --nat-gateway-ids $NAT --output table
ms ec2 describe-route-tables --route-table-ids $RT
