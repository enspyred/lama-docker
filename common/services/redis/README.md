The following should be placed in /etc/rc.local on the Redis HOST machine:

```
echo 1 > /proc/sys/vm/overcommit_memory
echo never > /sys/kernel/mm/transparent_hugepage/enabled
echo 511 > /proc/sys/net/core/somaxconn
```

These values belong to the host, and can't be changed from inside Docker.
