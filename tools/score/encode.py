"""Encode interleaved stereo float32 PCM with the system's libvorbis and libogg."""
import ctypes as c
import os, sys, zlib
from pathlib import Path

def library(name):
    return c.CDLL(os.environ['VORBIS_'+name.upper()])

ogg, vorbis, enc = map(library, ['ogg','vorbis','vorbisenc'])
class Page(c.Structure):
    _fields_=[('header',c.c_void_p),('n',c.c_long),('body',c.c_void_p),('m',c.c_long)]

# Opaque, aligned scratch space for the codec's working structs.
def context():
    return (c.c_long*1024)()

vorbis.vorbis_analysis_buffer.restype=c.POINTER(c.POINTER(c.c_float))
def encode(src):
    dst=Path('assets/audio',str(src.relative_to(sys.argv[1]))).with_suffix('.ogg')
    info,comment,dsp,block,stream,packet,h1,h2,h3=[context() for _ in range(9)]
    vorbis.vorbis_info_init(info)
    assert enc.vorbis_encode_init_vbr(info,2,32000,c.c_float(.48))==0
    vorbis.vorbis_comment_init(comment)
    vorbis.vorbis_comment_add_tag(comment,b'TITLE',dst.stem.encode())
    vorbis.vorbis_comment_add_tag(comment,b'ALBUM',b'Black Bloom - temporary game audio')
    assert vorbis.vorbis_analysis_init(dsp,info)==0
    vorbis.vorbis_block_init(dsp,block)
    ogg.ogg_stream_init(stream,c.c_int(zlib.crc32(dst.stem.encode())))
    vorbis.vorbis_analysis_headerout(dsp,comment,h1,h2,h3)
    for h in [h1,h2,h3]:
        ogg.ogg_stream_packetin(stream,h)
    page=Page()
    with src.open('rb') as source,dst.open('wb') as out:
        def drain(fn):
            while fn(stream,c.byref(page))>0:
                out.write(c.string_at(page.header,page.n))
                out.write(c.string_at(page.body,page.m))
        drain(ogg.ogg_stream_flush)
        while True:
            data=source.read(4096*8)
            count=len(data)//8
            if count:
                pcm=vorbis.vorbis_analysis_buffer(dsp,count)
                samples=memoryview(data).cast('f')
                for ch in range(2):
                    c.memmove(pcm[ch],samples[ch::2].tobytes(),count*4)
            vorbis.vorbis_analysis_wrote(dsp,count)
            while vorbis.vorbis_analysis_blockout(dsp,block)==1:
                vorbis.vorbis_analysis(block,None)
                vorbis.vorbis_bitrate_addblock(block)
                while vorbis.vorbis_bitrate_flushpacket(dsp,packet):
                    ogg.ogg_stream_packetin(stream,packet)
                    drain(ogg.ogg_stream_pageout)
            if not count: break
        drain(ogg.ogg_stream_flush)
    ogg.ogg_stream_clear(stream)
    vorbis.vorbis_block_clear(block)
    vorbis.vorbis_dsp_clear(dsp)
    vorbis.vorbis_comment_clear(comment)
    vorbis.vorbis_info_clear(info)
    print(dst,dst.stat().st_size)
for src in sorted(Path(sys.argv[1]).rglob('*.pcm')):
    encode(src)
