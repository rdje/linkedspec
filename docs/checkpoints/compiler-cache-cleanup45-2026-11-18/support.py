"""Pure classification and bounded descriptor access for cleanup46.3."""
from collections import OrderedDict
from pathlib import Path
import hashlib,os,stat,struct

SOURCES=('rust/target/debug/incremental', '.linkedspec-data/cache/nested-tree-rust-emitted-target/debug/incremental')

def identity(info):
    return [info.st_mode,info.st_dev,info.st_ino,info.st_size,info.st_mtime_ns,
            info.st_ctime_ns,info.st_blocks,info.st_nlink]

def canonical_parts(relative):
    if not isinstance(relative,str) or not relative or relative.startswith('/'):
        raise ValueError('non-relative candidate')
    parts=relative.split('/')
    if any(p in ('','.', '..') for p in parts):raise ValueError('non-canonical candidate')
    return parts

def name_kind(relative):
    parts=canonical_parts(relative);name=parts[-1]
    if len(parts)<3 or parts[0] not in ('debug','release'):return None
    if parts[1]=='deps' and len(parts)==3:
        if name.endswith('.o'):return 'object'
        if name.endswith('.bc'):return 'bitcode'
        if name.startswith('lib') and name.endswith('.rlib'):return 'archive'
        if name.startswith('lib') and name.endswith('.rmeta'):return 'metadata'
    if parts[1]=='incremental' and len(parts)>3:
        if name.endswith('.o'):return 'object'
        if name.endswith('.bc'):return 'bitcode'
        if name.endswith('.rmeta'):return 'metadata'
        if name in ('dep-graph.bin','query-cache.bin','work-products.bin'):return 'incremental'
    return None

def header_kind(header):
    if header.startswith(b'!<arch>\n'):return 'archive'
    if header.startswith(b'rust\0\0\0'):return 'metadata'
    if header.startswith(b'RSIC'):return 'incremental'
    if header.startswith((b'BC\xc0\xde',b'\xde\xc0\x17\x0b')):return 'bitcode'
    if len(header)>=16:
        if header[:4] in (b'\xcf\xfa\xed\xfe',b'\xce\xfa\xed\xfe') and struct.unpack('<I',header[12:16])[0]==1:return 'object'
        if header[:4] in (b'\xfe\xed\xfa\xcf',b'\xfe\xed\xfa\xce') and struct.unpack('>I',header[12:16])[0]==1:return 'object'
    if len(header)>=18 and header.startswith(b'\x7fELF') and header[5] in (1,2):
        if struct.unpack('<H' if header[5]==1 else '>H',header[16:18])[0]==1:return 'object'
    return None

def compatible(relative,actual_kind):
    expected=name_kind(relative)
    return expected is not None and (expected==actual_kind or expected=='object' and actual_kind=='bitcode')

def metadata_eligible(relative,info,cutoff,device):
    return (stat.S_ISREG(info[0]) and not info[0]&0o111 and info[1]==device
            and info[4]<cutoff and name_kind(relative) is not None)

def closed_links(observed,nlink,consistent=True):
    return bool(consistent and observed>0 and observed==nlink)

def check_inode(actual,saved,expected_links,expected_ctime=None):
    if any(actual[index]!=saved[index] for index in (0,1,2,3,4,6)):
        raise ValueError('inode payload identity changed')
    if actual[7]!=expected_links:raise ValueError('link count changed')
    if expected_ctime is not None and actual[5]!=expected_ctime:
        raise ValueError('inode ctime changed')

def check_hash(fd,expected):
    if digest_fd(fd)!=expected:raise ValueError('payload hash changed')

def artifact_paths(record):
    claims=record.get('claims')
    if not isinstance(claims,list):raise ValueError('claim list missing')
    for claim in claims:
        durability=claim.get('durability')
        if not isinstance(durability,dict):raise ValueError('durability missing')
        inputs=durability.get('inputs',[])
        if not isinstance(inputs,list):raise ValueError('artifact inputs malformed')
        for item in inputs:
            path=item.get('path')
            if not isinstance(path,str) or not path:raise ValueError('artifact path missing')
            yield path

def digest_fd(fd):
    os.lseek(fd,0,os.SEEK_SET);digest=hashlib.sha256()
    while True:
        chunk=os.read(fd,1024*1024)
        if not chunk:break
        digest.update(chunk)
    return digest.hexdigest()

class ConfinedTree:
    """Never follow a source parent/file symlink or enter another repository."""
    def __init__(self,root,relative,expected_root,directories):
        if relative not in SOURCES + tuple(path+'-cleanup45-quarantine' for path in SOURCES):raise ValueError('wrong disposal root')
        self.root=Path(root);self.device=expected_root[1];self.directories=directories;self.cache=OrderedDict()
        path=self.root/relative
        for parent in (path,*path.parents):
            if not parent.is_relative_to(self.root):continue
            if parent.is_symlink():raise ValueError('symbolic ancestor')
            if parent!=self.root and os.path.lexists(parent/'.git'):raise ValueError('nested repository ancestor')
        self.fd=os.open(path,os.O_RDONLY|os.O_DIRECTORY|os.O_NOFOLLOW)
        info=os.fstat(self.fd)
        if [info.st_mode,info.st_dev,info.st_ino]!=expected_root[:3]:self.close();raise ValueError('root identity changed')
    def parent(self,relative):
        parts=canonical_parts(relative);key='/'.join(parts[:-1])
        if key in self.cache:
            fd=self.cache.pop(key);self.cache[key]=fd;self.no_repository(fd);return fd,parts[-1]
        current=os.dup(self.fd);walk=[]
        try:
            for part in parts[:-1]:
                walk.append(part);child=os.open(part,os.O_RDONLY|os.O_DIRECTORY|os.O_NOFOLLOW,dir_fd=current);os.close(current);current=child
                info=os.fstat(current);expected=self.directories.get('/'.join(walk))
                if expected is None or [info.st_mode,info.st_dev,info.st_ino]!=expected[:3] or info.st_dev!=self.device:raise ValueError('parent identity changed')
                self.no_repository(current)
            self.cache[key]=current;current=None
            while len(self.cache)>32:os.close(self.cache.popitem(last=False)[1])
            return self.cache[key],parts[-1]
        finally:
            if current is not None:os.close(current)
    @staticmethod
    def no_repository(fd):
        try:os.stat('.git',dir_fd=fd,follow_symlinks=False)
        except FileNotFoundError:return
        raise ValueError('repository boundary')
    def open(self,relative):
        parent,name=self.parent(relative);return os.open(name,os.O_RDONLY|os.O_NOFOLLOW,dir_fd=parent)
    def stat(self,relative):
        parent,name=self.parent(relative);return os.stat(name,dir_fd=parent,follow_symlinks=False)
    def unlink(self,relative):
        parent,name=self.parent(relative);os.unlink(name,dir_fd=parent)
    def close(self):
        for fd in self.cache.values():os.close(fd)
        self.cache.clear()
        if getattr(self,'fd',None) is not None:os.close(self.fd);self.fd=None
