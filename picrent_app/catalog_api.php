<?php
date_default_timezone_set('Asia/Jakarta');
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');
if ($_SERVER['REQUEST_METHOD']==='OPTIONS') { http_response_code(204); exit; }
if ($_SERVER['REQUEST_METHOD']!=='GET') { http_response_code(405); echo json_encode(['success'=>false,'message'=>'Method not allowed']); exit; }
try {
 $pdo=new PDO("mysql:host=127.0.0.1;dbname=db_picrent;charset=utf8mb4","root","",[
  PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION,
  PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC
 ]);
 $pdo->exec("CREATE TABLE IF NOT EXISTS catalog_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  item_type ENUM('FOTOGRAFER','VIDEOGRAFER','KAMERA','LENSA') NOT NULL,
  name VARCHAR(180) NOT NULL, brand VARCHAR(100) DEFAULT '', category VARCHAR(120) DEFAULT '',
  description TEXT, price INT NOT NULL DEFAULT 0, image_url VARCHAR(500) DEFAULT '',
  stock INT NOT NULL DEFAULT 1, is_available TINYINT(1) NOT NULL DEFAULT 1,
  details_json LONGTEXT, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_catalog_type(item_type), INDEX idx_catalog_active(is_available)
 ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
 $type=strtoupper(trim($_GET['type']??''));
 $allowed=['FOTOGRAFER','VIDEOGRAFER','KAMERA','LENSA'];
 if ($type!=='' && !in_array($type,$allowed,true)) { http_response_code(400); echo json_encode(['success'=>false,'message'=>'Jenis katalog tidak valid']); exit; }
 $sql="SELECT id,item_type,name,brand,category,description,price,image_url,stock,is_available,details_json FROM catalog_items WHERE is_available=1 AND stock>0";
 $args=[];
 if($type!==''){ $sql.=" AND item_type=?"; $args[]=$type; }
 $sql.=" ORDER BY updated_at DESC,id DESC";
 $st=$pdo->prepare($sql); $st->execute($args);
 $items=[];
 foreach($st->fetchAll() as $row){
  $details=json_decode($row['details_json']??'{}',true);
  if(!is_array($details)) $details=[];
  $items[]=array_merge($details,[
   'id'=>(int)$row['id'],'item_type'=>$row['item_type'],'name'=>$row['name'],
   'brand'=>$row['brand'],'category'=>$row['category'],'specialty'=>$row['category'],
   'description'=>$row['description'],'price'=>(int)$row['price'],
   'pricePerSession'=>(int)$row['price'],'image'=>$row['image_url'],
   'avatar'=>$row['image_url'],'portfolio'=>$row['image_url'],
   'stock'=>(int)$row['stock'],'is_available'=>(bool)$row['is_available']
  ]);
 }
 echo json_encode(['success'=>true,'data'=>$items],JSON_UNESCAPED_UNICODE|JSON_UNESCAPED_SLASHES);
} catch(Throwable $e) {
 http_response_code(500);
 echo json_encode(['success'=>false,'message'=>'Gagal mengambil katalog. Pastikan database db_picrent aktif.']);
}
