#!/bin/bash
#压缩每台机器每天产生的日志文件，保留压缩包，删除初始文件
# 流程:生产，压缩，备份，删除


#记录本脚本生成日志文件的日志
log_out(){
    log_path=compress.log
    echo "$1">>${log_path}
}


#生产日志文件：按照时分秒的格式（如：121036），每十秒生成一个日志文件
produce_log_files(){
    while true
    do
        ip_prefix=192.168.199
        TIME_INTERVAL=10

        #生成一个2-8之间的随机数
        let "ip_count=RANDOM % 7 +2"

         #声明一个带索引的数组，存放ip
         declare -a ip_arr

        #将ip存放到数组中
        for i in $(seq 1 ${ip_count})
        do
            ip_arr[i]=${ip_prefix}.$(expr $i + 10)
        done
         #遍历数组，生成日志文件
         now_time=$(date "+%H%M%S")
         for ip in "${ip_arr[@]}"
            do
                file_name="${ip}_${now_time}"
                log_out "生成日志文件：${file_name}.access.log"
                touch "${file_name}.access.log"
         done
         sleep "${TIME_INTERVAL}"
    done 
}

#压缩日志文件：循环扫描，将同一时间段产生的日志文件压缩到同一个压缩包中，压缩成功后将原来的日志文件备份并删除
compress_log_files(){
    while true
    do
        sleep 1  #每隔一秒钟扫描一次 
        #最后，compress_time 拿到最新的那个时间标记（sort -r 降序排序）
        compress_time=$(find . -name "*.access.log" -exec basename {} \;|awk -F_ '{print $2}'|awk -F. '{print $1}'|sort -r|uniq|awk 'NR==1{print}')
        
        if [ -z "${compress_time}" ];then
            continue
        fi

        log_out "开始压缩${compress_time}时间段内的文件"
       # find . -name "*${compress_time}.access.log"|xargs tar -czPf "log_compress_${compress_time}.tar.gz"

        #    压缩成功                                              log_compress_${compress_time}.tar.gz压缩包存在  --->  删除原日志文件
        if find . -name "*${compress_time}.access.log" -print0 | xargs -0 -r tar -czPf "log_compress_${compress_time}.tar.gz";then
            find . -name "*${compress_time}.access.log" -exec rm -f {} \;
            log_out "${compress_time}时间段内的文件压缩成功"
        else
            log_out "${compress_time}时间段内的文件压缩失败"
        fi 
    done

}

produce_log_files &
compress_log_files &
