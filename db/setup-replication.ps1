$ErrorActionPreference = 'Stop'

Write-Host 'Preparando usuario de replicacion en mysql_principal...'
docker compose exec -T mysql_principal mysql -uroot -proot -e "CREATE USER IF NOT EXISTS 'repl'@'%' IDENTIFIED BY 'replpass'; GRANT REPLICATION SLAVE, REPLICATION CLIENT ON *.* TO 'repl'@'%'; FLUSH PRIVILEGES;"

$status = docker compose exec -T mysql_principal mysql -N -uroot -proot -e "SHOW MASTER STATUS;"
$fields = ($status.Trim() -split '\s+')
$binlogFile = $fields[0]
$binlogPosition = $fields[1]

if ([string]::IsNullOrWhiteSpace($binlogFile) -or [string]::IsNullOrWhiteSpace($binlogPosition)) {
    throw 'No se pudo obtener la posicion del binlog del nodo primario.'
}

Write-Host "Configurando secundario desde ${binlogFile}:$binlogPosition..."
docker compose exec -T mysql_secundario mysql -uroot -proot -e "STOP REPLICA; RESET REPLICA ALL; CHANGE REPLICATION SOURCE TO SOURCE_HOST='mysql_principal', SOURCE_PORT=3306, SOURCE_USER='repl', SOURCE_PASSWORD='replpass', SOURCE_LOG_FILE='$binlogFile', SOURCE_LOG_POS=$binlogPosition, GET_SOURCE_PUBLIC_KEY=1; START REPLICA;"

Write-Host 'Estado de la replicacion:'
docker compose exec -T mysql_secundario mysql -uroot -proot -e "SHOW REPLICA STATUS\G"
