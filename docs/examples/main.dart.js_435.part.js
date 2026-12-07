((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var B,C,E,F,D,A={
fY(d,e,f,g){return new A.cgq(g,f,e,d,null)},
lpe(d){var x,w,v,u,t,s,r="RenderBox was not laid out: "
for(x=d,w=C.O;;x=t){v={}
if(x instanceof F.x8){u=x.gQ3()
if(u==null){v=d.fy
if(v==null)v=B.Q(B.c6(r+B.aT(d).I(0)+"#"+B.cO(d)))
v=new B.F(0,0,0+v.a,0+v.b)}else v=u.cn(w)
return v}v.a=null
v.b=0
x.dK(new A.i1b(v))
t=v.a
if(v.b!==1||t==null){v=d.fy
if(v==null)v=B.Q(B.c6(r+B.aT(d).I(0)+"#"+B.cO(d)))
return new B.F(0,0,0+v.a,0+v.b)}s=t.b
if(s instanceof B.dT){v=s.a
w=new B.t(w.a+v.a,w.b+v.b)}}},
kNT(d,e,f){var x
switch(d.a){case 0:x=C.t1
break
case 1:x=new B.B(e,0)
break
case 2:x=new B.B(e/2,0)
break
case 3:x=f>1?new B.B(0,e/(f-1)):C.t1
break
case 4:if(f>0){x=e/f
x=new B.B(x/2,x)}else x=C.t1
break
case 5:if(f>0){x=e/(f+1)
x=new B.B(x,x)}else x=C.t1
break
default:x=null}return x},
cgq:function cgq(d,e,f,g,h){var _=this
_.r=d
_.x=e
_.y=f
_.c=g
_.a=h},
NV:function NV(d,e,f){this.dv$=d
this.ae$=e
this.a=f},
aXR:function aXR(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.F=d
_.X=e
_.a6=f
_.ad=g
_.ak=h
_.aF=i
_.aD=j
_.S=k
_.cl$=l
_.a3$=m
_.bA$=n
_.dy=o
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=p
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
i1c:function i1c(){},
i1b:function i1b(d){this.a=d},
i1d:function i1d(){},
i1f:function i1f(){},
i1e:function i1e(){},
i1h:function i1h(){},
i1g:function i1g(){},
hpN:function hpN(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
d_8:function d_8(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=0},
bFJ:function bFJ(d){var _=this
_.a=d
_.e=_.d=_.c=_.b=0},
dtm:function dtm(){},
dtn:function dtn(){}}
B=c[0]
C=c[2]
E=c[411]
F=c[302]
D=c[327]
A=a.updateHolder(c[286],A)
A.cgq.prototype={
aJ(d){var x=B.cZ(d)
x=new A.aXR(C.K,D.Z,this.r,D.Z,this.x,this.y,x,C.d,0,null,null,new B.bb(),B.aX())
x.aI()
x.E(0,null)
return x},
b_(d,e){var x
y.l.a(e)
e.si2(C.K)
e.si6(D.Z)
e.snT(this.r)
e.savV(D.Z)
e.sDv(this.x)
e.sarF(this.y)
x=B.cZ(d)
e.sbU(x)
e.sawx(C.d)}}
A.NV.prototype={}
A.aXR.prototype={
si2(d){if(this.F===d)return
this.F=d
this.af()},
si6(d){if(this.X===d)return
this.X=d
this.af()},
snT(d){if(this.a6===d)return
this.a6=d
this.af()},
savV(d){if(this.ad===d)return
this.ad=d
this.af()},
sDv(d){if(this.ak===d)return
this.ak=d
this.af()},
sarF(d){if(this.aF===d)return
this.aF=d
this.af()},
sbU(d){if(this.aD==d)return
this.aD=d
this.af()},
sawx(d){if(this.S===d)return
this.S=d
this.af()},
gagA(){switch(this.F.a){case 0:var x=this.aD===C.I
break
case 1:x=this.S===C.js
break
default:x=null}return x},
gagz(){switch(this.F.a){case 0:var x=this.S===C.js
break
case 1:x=this.aD===C.I
break
default:x=null}return x},
f_(d){if(!(d.b instanceof A.NV))d.b=new A.NV(null,null,C.O)},
bTv(d,e){var x,w,v,u,t,s,r,q,p=this,o=e.a,n=e.b,m=d.a-e.c,l=d.b-e.d
switch(p.F.a){case 0:x=new B.dA([o,m,n,l])
break
case 1:x=new B.dA([n,l,o,m])
break
default:x=null}x=x.a
w=x[0]
v=x[1]
u=x[2]
t=x[3]
x=new A.i1c()
s=x.$1(p.gagA()?v:w)
r=x.$1(p.gagA()?w:v)
q=x.$1(p.gagz()?t:u)
return new B.dA([s,r,q,x.$1(p.gagz()?u:t)])},
buM(d,e,f){var x,w,v,u,t,s,r
for(x=d;;x=v){if(x instanceof F.x8){w=x.H$
if(w==null)break
v=w.gct()
u=C.aK.dD(w.dy,e,v)
t=y.b.a(f.b3(0,u))
s=x.aa.Y(x.ar).lg(t)
v=s.a
r=s.b
return new B.F(v,r,v+u.a,r+u.b)}if(!(x instanceof B.jF)||x.H$==null)break
v=x.H$
v.toString}return new B.F(0,0,0+f.a,0+f.b)},
aKH(a2,a3,a4){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=k.F===C.K,i=j?new B.E(0,a2.b,0,1/0):new B.E(0,1/0,0,a2.d),h=j?a2.b:a2.d,g=B.a([],y.o),f=y.v,e=new A.bFJ(B.a([],f)),d=k.a3$,a0=B.a8(k).k("as.1"),a1=h+1e-10
while(d!=null){x=a4.$2(d,i)
w=k.bTv(x,a3.$3(d,i,x))
v=j?x.a:x.b
u=j?x.b:x.a
t=e.a
if(t.length===0)s=0
else{r=k.a6
q=C.e.gb9(t).d.a[1]
s=Math.max(0,r-q-w.a[0])}if(t.length!==0&&e.b+s+v>a1){g.push(e)
e=new A.bFJ(B.a([],f))}t=e.a
if(t.length===0)r=0
else{r=k.a6
q=C.e.gb9(t).d.a[1]
r=Math.max(0,r-q-w.a[0])}t.push(new A.d_8(d,v,u,w,r))
e.b=e.b+(r+v)
e.c=Math.max(e.c,u)
t=d.b
t.toString
d=a0.a(t).ae$}if(e.a.length!==0)g.push(e)
for(f=g.length,p=0;p<g.length;g.length===f||(0,B.K)(g),++p)g[p].ckj(k.aF)
o=B.a([],y.h)
for(n=0,m=0,l=0;l<g.length;++l){f=g[l]
n=Math.max(n,f.b)
s=l===0?0:Math.max(0,k.ak-g[l-1].e-f.d)
o.push(s)
m+=s+g[l].c}return new A.hpN(g,o,a2.aH(j?new B.A(n,m):new B.A(m,n)),m)},
ci(d){return this.aKH(d,this.gbuL(),new A.i1d()).c},
b7(d){var x
switch(this.F.a){case 0:x=this.aCN(new A.i1f())
break
case 1:x=this.ci(new B.E(0,1/0,0,d)).a
break
default:x=null}return x},
b1(d){var x
switch(this.F.a){case 0:x=this.ci(E.bL).a
break
case 1:x=this.ci(new B.E(0,1/0,0,d)).a
break
default:x=null}return x},
aV(d){var x
switch(this.F.a){case 0:x=this.ci(new B.E(0,d,0,1/0)).b
break
case 1:x=this.aCN(new A.i1e())
break
default:x=null}return x},
b0(d){var x
switch(this.F.a){case 0:x=this.ci(new B.E(0,d,0,1/0)).b
break
case 1:x=this.ci(E.bL).b
break
default:x=null}return x},
aCN(d){var x,w=this.a3$,v=B.a8(this).k("as.1"),u=0
while(w!=null){u=Math.max(u,B.eL(d.$1(w)))
x=w.b
x.toString
w=v.a(x).ae$}return u},
iE(d){return this.u5(d)},
bG(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5=this,a6=a5.aKH(y.a.a(B.M.prototype.ga5.call(a5)),new A.i1g(),new A.i1h())
a5.fy=a6.c
x=a5.F===C.K
w=x?a5.gL().a:a5.gL().b
v=x?a5.gL().b:a5.gL().a
u=Math.max(0,v-a6.d)
t=a6.a
s=A.kNT(a5.ad,u,t.length)
r=s.a
q=s.b
for(p=y.B,o=a6.b,n=r,m=0;m<t.length;++m){l=t[m]
k=o[m]
n+=k+(m===0?0:q)
k=a5.X
j=Math.max(0,w-l.b)
i=l.a
h=i.length
g=A.kNT(k,j,h)
f=g.a
e=g.b
for(d=f,a0=0;a0<h;++a0){a1=i[a0]
k=a0===0?0:e
d+=a1.e+k
a2=a5.gagA()?w-d-a1.b:d
a3=n+a1.f
a4=a5.gagz()?v-a3-a1.c:a3
k=a1.a.b
k.toString
p.a(k)
k.a=x?new B.t(a2,a4):new B.t(a4,a2)
d+=a1.b}n+=l.c}},
d9(d,e){return this.i1(d,e)},
U(d,e){return this.hU(d,e)}}
A.hpN.prototype={}
A.d_8.prototype={}
A.bFJ.prototype={
ckj(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this
for(x=l.a,w=x.length,v=d.a,u=1/0,t=1/0,s=0;s<w;++s){r=x[s]
q=l.c
p=r.c
o=q-p
switch(v){case 0:n=0
break
case 1:n=o
break
case 2:n=o/2
break
default:n=null}r.f=n
m=r.d.a
u=Math.min(u,n+m[2])
t=Math.min(t,q-n-p+m[3])}l.d=isFinite(u)?u:0
l.e=isFinite(t)?t:0}}
A.dtm.prototype={
aR(d){var x,w,v
this.dO(d)
x=this.a3$
for(w=y.B;x!=null;){x.aR(d)
v=x.b
v.toString
x=w.a(v).ae$}},
aw(){var x,w,v
this.dP()
x=this.a3$
for(w=y.B;x!=null;){x.aw()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.dtn.prototype={}
var z=a.updateTypes(["q(q)","F(D,E,A)"])
A.i1c.prototype={
$1(d){return Math.max(0,d)},
$S:4}
A.i1b.prototype={
$1(d){var x=this.a
x.a=d;++x.b},
$S:27}
A.i1d.prototype={
$2(d,e){return d.a8(C.aK,e,d.gct())},
$S:45}
A.i1f.prototype={
$1(d){return d.a8(C.b0,1/0,d.gbf())},
$S:40}
A.i1e.prototype={
$1(d){return d.a8(C.be,1/0,d.gbs())},
$S:40}
A.i1h.prototype={
$2(d,e){d.bB(e,!0)
return d.gL()},
$S:45}
A.i1g.prototype={
$3(d,e,f){return A.lpe(d)},
$S:1427};(function installTearOffs(){var x=a.installInstanceTearOff,w=a._instance_1u
var v
x(v=A.aXR.prototype,"gbuL",0,3,null,["$3"],["buM"],1,0,0)
w(v,"gbf","b7",0)
w(v,"gaG","b1",0)
w(v,"gbs","aV",0)
w(v,"gbk","b0",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.cgq,B.dq)
v(A.NV,B.dJ)
v(A.dtm,B.D)
v(A.dtn,A.dtm)
v(A.aXR,A.dtn)
u(B.cV,[A.i1c,A.i1b,A.i1f,A.i1e,A.i1g])
u(B.dx,[A.i1d,A.i1h])
u(B.Z,[A.hpN,A.d_8,A.bFJ])
x(A.dtm,B.as)
w(A.dtn,B.bk)})()
B.cr(b.typeUniverse,JSON.parse('{"NV":{"dJ":["D"],"dT":[],"eU":["D"],"ev":[]},"cgq":{"dq":[],"aZ":[],"b":[]},"aXR":{"bk":["D","NV"],"D":[],"as":["D","NV"],"M":[],"b1":[],"as.1":"NV","bk.1":"NV","bk.0":"D","as.0":"D"}}'))
var y={a:B.I("E"),v:B.I("p<d_8>"),o:B.I("p<bFJ>"),h:B.I("p<q>"),b:B.I("t"),B:B.I("NV"),l:B.I("aXR")}};
(a=>{a["/4Cocwg/DAoq1tsem7QJTD2D8Kg="]=a.current})($__dart_deferred_initializers__);