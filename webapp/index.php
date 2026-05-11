<?php
$hostname = gethostname();
$local_ip = $_SERVER['SERVER_ADDR'];
?>
<!DOCTYPE html>
<html>
<head>
    <title>Backend Server</title>
    <style>
        body { font-family: Arial, sans-serif; text-align: center; padding: 50px; }
        .backend1 { color: blue; }
        .backend2 { color: green; }
        .info { background: #f0f0f0; padding: 20px; border-radius: 10px; display: inline-block; }
    </style>
</head>
<body>
    <div class="info">
        <h1 class="<?php echo ($hostname == 'web1') ? 'backend1' : 'backend2'; ?>">
            <?php echo "Hello from Backend " . (($hostname == 'web1') ? '1' : '2'); ?>
        </h1>
        <p><strong>Hostname:</strong> <?php echo $hostname; ?></p>
        <p><strong>IP Address:</strong> <?php echo $local_ip; ?></p>
        <p><strong>Current Time:</strong> <?php echo date('Y-m-d H:i:s'); ?></p>
        <p><strong>Server Software:</strong> Apache/2.4</p>
    </div>
</body>
</html>
