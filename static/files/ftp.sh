#!/bin/bash
#一键搭建ftp服务

FTP_USER=ftpuser
FTP_PASS="你自己的密码"
CONF_FILE="/etc/vsftpd/vsftpd.conf"
FTP_LOCAL_ROOT="/data/ftp_sources"


#关闭防火墙、selinux
systemctl stop firewalld 2>/dev/null
setenforce 0 2>/dev/null

#修改配置文件,若这一行配置不存在，就追加
change_conf(){
    check=$1
    grep "${check}" ${CONF_FILE}||echo "${check}" >>${CONF_FILE}

}

#安装ftp服务
yum install -y vsftpd

#创建登录用户(若用户已经存在就不创建)
id "${FTP_USER}" &>/dev/null || useradd -s /sbin/nologin "${FTP_USER}"

#设置登陆密码
echo "$FTP_PASS"|passwd --stdin $FTP_USER

#创建ftp根目录（若已经存在就不创建）
[ -d $FTP_LOCAL_ROOT ] || mkdir -p $FTP_LOCAL_ROOT

#改变FTP_LOCAL_ROOT所属的用户和用户组(默认是root创建的，不改ftp可能无权操作该用户)
chown -R ${FTP_USER}:${FTP_USER} "${FTP_LOCAL_ROOT}"

#将/sbin/nologin放到/etc/shells，为了反复执行脚本的时候，不重复放入
grep "/sbin/nologin" /etc/shells || echo "/sbin/nologin" >> /etc/shells

#备份配置文件(首次执行才备份，避免覆盖原始备份)
[ -f "${CONF_FILE}_bak" ] || cp "${CONF_FILE}" "${CONF_FILE}_bak"


#修改配置文件(调用函数进行修改)
change_conf "listen_port=8090"
change_conf "chroot_local_user=YES"
change_conf "chroot_list_enable=NO"
change_conf "allow_writeable_chroot=YES"
change_conf "userlist_deny=NO"
change_conf "userlist_file=/etc/vsftpd/user_list"
change_conf "local_root=/data/ftp_sources"
change_conf "vsftpd_log_file=/var/log/vsftpd.log"

#注释配置文件
sed -i 's/^listen=NO/#listen=NO/' ${CONF_FILE}
sed -i 's/^listen_ipv6=/#listen_ipv6=/' ${CONF_FILE}

#备份其他可以登录ftp的用户(首次执行才备份，避免覆盖原始备份)
[ -f /etc/vsftpd/user_list_bak ]||cp /etc/vsftpd/user_list /etc/vsftpd/user_list_bak
#删除其他可以登录ftp的用户
echo "ftpuser" > /etc/vsftpd/user_list

#开启服务
systemctl start vsftpd