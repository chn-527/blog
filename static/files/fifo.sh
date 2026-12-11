#! /bin/bash
# 多进程实战---测试192.168.199.1-254能否ping通


#创建管道，并创建文件描述符绑定该管道
pipe_path=/tmp/pipe1
mkfifo $pipe_path
exec 6<>$pipe_path

#设置最大进程数
max_processes=10
if [ $# -eq 1 ];then
    max_processes=$1
fi

#初始化管道
for i in $(seq 1 $max_processes)
do
    echo "fifo">&6
done

#定义函数用来进行ping任务
ping_ip(){
    ip=$ip_prefix.$1
    if ping ${ip} -c1 -W2 >/dev/null 2>/dev/null;then
        echo "${ip}可达"
    else
        echo "${ip}不可达"
    fi
    echo "fifo">&6
}

#循环去执行函数，38行的参数会传到第24行
ip_prefix=192.168.199
for i in $(seq 1 254)
do 
    read -u6
    ping_ip $i &
done

wait    #原地等待，等所有子进程执行完毕之后，再往下执行主进程的代码 
rm -f ${pipe_path}    #任务全部完成之后，删除之前创建的管道，方便多次调用脚本