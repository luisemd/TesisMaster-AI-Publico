docker exec namenode hdfs dfs -mkdir -p /tesismaster/procesado
docker exec namenode hdfs dfs -chown -R hadoop /tesismaster/raw
docker exec namenode hdfs dfs -chmod -R 755 /tesismaster/raw
docker exec namenode hdfs dfs -chown -R jovyan /tesismaster/procesado
docker exec namenode hdfs dfs -chmod 755 /tesismaster/procesado
docker exec namenode hdfs getconf -confKey dfs.permissions.enabled
docker exec namenode hdfs dfs -getfacl /tesismaster/raw
docker exec namenode hdfs dfs -getfacl /tesismaster/procesado
