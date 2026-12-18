#!/bin/bash
# Waits for SQL Server, creates the database and applies the EF Core schema.
set -e
SQLCMD=/opt/mssql-tools18/bin/sqlcmd
for i in $(seq 1 60); do
  if $SQLCMD -S db -U sa -P "$SA_PASSWORD" -C -Q "SELECT 1" > /dev/null 2>&1; then break; fi
  echo "Waiting for SQL Server ($i)..."; sleep 2
done
$SQLCMD -S db -U sa -P "$SA_PASSWORD" -C -Q "IF DB_ID('UAS_Clara0607') IS NULL CREATE DATABASE UAS_Clara0607"
$SQLCMD -S db -U sa -P "$SA_PASSWORD" -C -d UAS_Clara0607 -i /schema.sql
echo "Database ready."
