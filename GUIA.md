# Guía para principiantes

## 1. Instalar (una sola vez)
- Docker Desktop, AWS CLI v2 y, si usas Windows, Git Bash (usa Git Bash para todos los comandos).

## 2. Encender MiniStack (terminal 1, déjala abierta)
    docker run -p 4566:4566 ministackorg/ministack

## 3. Preparar la terminal 2 (en la carpeta del YAML)
    export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=us-east-1
    export AWS_PAGER=""
    export MSYS_NO_PATHCONV=1   # Windows: evita que Git Bash altere nombres como /aws/lambda/...
    alias ms='aws --endpoint-url=http://localhost:4566'
La clave "test" es ficticia; no necesitas cuenta de AWS.

## 4. Crear la infraestructura
    ms cloudformation create-stack --stack-name andina --template-body file://INFRAESTRUCTURA_COMERCIAL_ANDINA.yaml --parameters ParameterKey=DBPassword,ParameterValue=CambiaEstaClave2026 --capabilities CAPABILITY_NAMED_IAM
    ms cloudformation describe-stacks --stack-name andina
Espera hasta ver CREATE_COMPLETE.

## 5. Capturas de infraestructura (una por comando)
    ms cloudformation describe-stack-resources --stack-name andina --output table
    ms ec2 describe-vpcs --output table
    ms ec2 describe-subnets --output table
    ms ec2 describe-route-tables
    ms ec2 describe-security-groups
    ms apigateway get-rest-apis
    API=$(ms cloudformation describe-stacks --stack-name andina --query "Stacks[0].Outputs[?OutputKey=='ApiId'].OutputValue" --output text)
    ms apigateway get-resources --rest-api-id $API --embed methods
    ms lambda get-function-configuration --function-name andina-procesar-pedido
    ms rds describe-db-instances
    B=andina-pedidos-000000000000
    ms s3api get-bucket-versioning --bucket $B
    ms s3api get-bucket-encryption --bucket $B
    ms s3api get-bucket-cors --bucket $B
    ms s3api get-public-access-block --bucket $B
    ms iam get-role --role-name andina-lambda-pedidos-role
    ms iam get-role-policy --role-name andina-lambda-pedidos-role --policy-name minimo-privilegio-pedidos

## 6. Demostrar Lambda
    echo '{"cliente":"Maria Quispe","producto":"Laptop","cantidad":2,"precio_unitario":2500}' > pedido.json
    ms lambda invoke --function-name andina-procesar-pedido --cli-binary-format raw-in-base64-out --payload file://pedido.json respuesta.json
    cat respuesta.json
    ms logs filter-log-events --log-group-name /aws/lambda/andina-procesar-pedido --query "events[].message" --output text
    ms s3 ls s3://$B/pedidos/

## 7. Probar por API Gateway
    KID=$(ms cloudformation describe-stacks --stack-name andina --query "Stacks[0].Outputs[?OutputKey=='ApiKeyId'].OutputValue" --output text)
    KEY=$(ms apigateway get-api-key --api-key $KID --include-value --query value --output text)
    URL=http://localhost:4566/restapis/$API/prod/_user_request_/pedidos
    curl -i -X POST $URL -H "x-api-key: $KEY" -d @pedido.json      # 201: procesado
    curl -i -X POST $URL -d @pedido.json                           # 403: sin clave
    curl -i -X POST $URL -H "x-api-key: $KEY" -d '{"cliente":""}'  # 400: datos inválidos

## Si algo falla
Borra y vuelve a crear:
    ms cloudformation delete-stack --stack-name andina

## Guion del video (3 a 5 minutos)
1. (30 s) "Comercial Andina necesita procesar pedidos sin servidores encendidos." Muestra el diagrama.
2. (45 s) Muestra el YAML (red, base de datos, S3, IAM, Lambda, API) y CREATE_COMPLETE.
3. (60 s) Muestra VPC, subredes, rutas, RDS y S3.
4. (30 s) Muestra la configuración de API Gateway y Lambda.
5. (60 s) Invoca Lambda, muestra la respuesta, los logs y el archivo en S3. Luego la prueba 403 o 400.
6. (30 s) Explica: Lambda por costo, subred privada para RDS, mínimo privilegio y que el NAT no se creó por una limitación de MiniStack.

## 8. Completar la rúbrica (con el stack creado; ejecuta desde la carpeta del repositorio)
Antes de capturar, muestra tu autoría:  whoami; date
    bash scripts/ec2_complemento.sh       # EC2 (fuera del stack)
    bash scripts/nat_complemento.sh       # NAT y ruta privada (fuera del stack)
    pip install s3cmd                     # requiere Python
    bash scripts/cors_y_herramientas.sh   # CORS y tiempos de AWS CLI y s3cmd
Ejecuta los complementos una sola vez y antes de borrar el stack, elimina esos recursos o reinicia MiniStack.

CrossFTP: crea una conexión de tipo S3 hacia localhost, puerto 4566, sin SSL, con usuario y clave "test", y sube un archivo. No está probado; si no conecta, documéntalo.
