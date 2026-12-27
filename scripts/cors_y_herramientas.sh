export AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=us-east-1 AWS_PAGER=""
B=andina-pedidos-000000000000
echo "--- CORS origen permitido"
curl -s -i -X OPTIONS http://localhost:4566/$B/x -H "Origin: https://www.comercialandina.example" -H "Access-Control-Request-Method: PUT"
echo "--- CORS origen no permitido"
curl -s -i -X OPTIONS http://localhost:4566/$B/x -H "Origin: https://otro.example" -H "Access-Control-Request-Method: PUT"
echo "--- AWS CLI"
head -c 5000000 /dev/urandom > prueba.bin
time aws --endpoint-url=http://localhost:4566 s3 cp prueba.bin s3://$B/pruebas/cli.bin
if command -v s3cmd >/dev/null; then
  echo "--- s3cmd"
  time s3cmd --access_key=test --secret_key=test --no-ssl --host=localhost:4566 --host-bucket=localhost:4566 put prueba.bin s3://$B/pruebas/s3cmd.bin
fi
