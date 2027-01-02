((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,L,I,G,H,K,E,A={
vZ1(d){var x,w,v,u,t,s,r
for(x=d.length,w=1/0,v=0;v<x;++v)for(u=d[v].b,t=u.length,s=1;s<t;++s){r=Math.abs(u[s].a-u[s-1].a)
if(r>0)w=Math.min(w,r)}return w},
v_8(d,e,f,g,h,i){var x,w,v,u,t=null
if(h!=null)return h.$1(d)
switch(f.a){case 0:return C.B.cF(E.aN(d,E.aB(e.gab()),t,t),"-","\u2212")
case 2:x=C.i.a0(d)
return g!=null&&x>=0&&x<g.length?g[x]:C.B.cF(E.aN(x+1,E.aB(e.gab()),t,t),"-","\u2212")
case 1:w=new B.b8(B.Hz(C.i.a0(d),0,!1),0,!1)
if(i==1/0||i==-1/0)return e.he(w)
if(i>=31536e6){v=e.gab()
u=e.gab()
return E.l6(v.k2,w,e.gcc(),u,e.gce())}if(i>=24192e5)return e.v3(w)
if(i>=864e5)return e.he(w)
v=e.gab()
u=e.gab()
return E.l6(v.id,w,e.gcc(),u,e.gce())+e.gig()+e.cbU(new K.dC(B.h9(w),B.iP(w),B.rM(w)))}},
o0(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0,a1){return new A.Ym(t,e,r,w,f,q,o,x,u,p,g,k,i,j,v,a0,a1,s,m,n,h,!1,l,null)},
mS7(d,e,f){var x,w=B.bM(d.a,e.a,f)
w.toString
x=B.bM(d.b,e.b,f)
x.toString
return new B.r(w,x)},
h9l(d){var x=d.r
x=x==null?null:x.length
return x==null?C.d.aQ(d.c,0,new A.pb3()):x},
wLn(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j
for(x=d.c,w=x.length,v=1/0,u=-1/0,t=1/0,s=-1/0,r=0;r<w;++r)for(q=x[r].b,p=q.length,o=0;o<p;++o){n=q[o]
m=n.a
if(!isFinite(m))continue
v=Math.min(v,m)
u=Math.max(u,m)
l=n.gd5()
if(l==null)continue
t=Math.min(t,l)
s=Math.max(s,l)}x=d.f
w=x===D.eP
if(w){u=Math.max(0,A.h9l(d)-1)
v=0}if(v>u){v=0
u=1}if(t>s){t=0
s=1}l=A.uUT(d,t,s)
if(d.Q!==D.k1)return new A.aw0(v,u,l.c,l.d,C.q2,C.q2)
q=new A.pb4()
p=l.c
m=l.d
k=q.$4(t,s,p,m)
if(x!==D.di)return new A.aw0(v,u,p,m,w?C.q2:q.$4(v,u,v,u),k)
j=M.c5N(1,!1,u,v,0,d.z)
x=j.c
w=j.d
return new A.aw0(x,w,p,m,q.$4(v,u,x,w),k)},
uUT(d,e,f){return M.c5N(1,d.y,f,e,0,d.z)},
uUP(d,e,f){return new A.h5n(d,e,f)},
i7c(d,e){var x,w,v
for(x=d,w=0;w<x;){v=w+x>>>1
if(e.$1(v))x=v
else w=v+1}return w},
i7i(d,e){return new B.r(A.i7c(d.length,new A.t_u(d,e)),A.i7c(d.length,new A.t_v(d,e))-1)},
vKj(d,e,f,g){var x=B.hF(null,1,d),w=B.hF(null,1,d),v=B.hF(null,0,d)
x.dI()
x.e9$.F(0,e)
w.dI()
w.e9$.F(0,e)
return new A.qyu(x,w,v,f,f,g,g)},
d9:function d9(d,e){this.a=d
this.b=e},
dO:function dO(d,e){this.a=d
this.b=e},
c5n:function c5n(d,e){this.a=d
this.b=e},
d_x:function d_x(d,e){this.a=d
this.b=e},
p8:function p8(d,e){this.a=d
this.b=e},
fU:function fU(d,e,f,g,h,i,j,k,l,m,n,o,p,q){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k
_.x=l
_.y=m
_.z=n
_.Q=o
_.as=p
_.at=q},
knL:function knL(d,e,f){this.a=d
this.b=e
this.c=f},
knM:function knM(d,e){this.a=d
this.b=e},
Ym:function Ym(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x,a0,a1,a2){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.y=k
_.z=l
_.Q=m
_.as=n
_.at=o
_.ax=p
_.ay=q
_.ch=r
_.CW=s
_.cx=t
_.cy=u
_.db=v
_.dx=w
_.dy=x
_.fr=a0
_.fx=a1
_.a=a2},
aw0:function aw0(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
dBt:function dBt(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t,u,v,w,x){var _=this
_.d=$
_.e=d
_.w=_.r=_.f=null
_.x=$
_.z=_.y=null
_.Hv$=e
_.ba6$=f
_.ba7$=g
_.R6$=h
_.a0b$=i
_.a0c$=j
_.ba8$=k
_.ajS$=l
_.ba9$=m
_.baa$=n
_.cbe$=o
_.a09$=p
_.a0a$=q
_.Dm$=r
_.a7J$=s
_.yl$=t
_.Vk$=u
_.Vl$=v
_.eW$=w
_.c_$=x
_.c=_.a=null},
pb8:function pb8(d){this.a=d},
pb7:function pb7(){},
pbd:function pbd(d){this.a=d},
pb3:function pb3(){},
pb4:function pb4(){},
pb9:function pb9(d,e,f){this.a=d
this.b=e
this.c=f},
pb6:function pb6(d,e){this.a=d
this.b=e},
pb5:function pb5(){},
pba:function pba(d,e){this.a=d
this.b=e},
pbb:function pbb(d,e){this.a=d
this.b=e},
pbc:function pbc(d,e){this.a=d
this.b=e},
Fz:function Fz(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
h5n:function h5n(d,e,f){var _=this
_.a=d
_.b=e
_.c=f
_.e=_.d=$},
oWs:function oWs(d,e,f){this.a=d
this.b=e
this.c=f},
oWq:function oWq(d,e){this.a=d
this.b=e},
oWr:function oWr(d,e){this.a=d
this.b=e},
t_u:function t_u(d,e){this.a=d
this.b=e},
t_v:function t_v(d,e){this.a=d
this.b=e},
qyu:function qyu(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
ckG:function ckG(d,e){this.a=d
this.b=e},
bKs:function bKs(){},
p6f:function p6f(d){this.a=d},
p6e:function p6e(){},
p6g:function p6g(d,e,f){this.a=d
this.b=e
this.c=f},
p6h:function p6h(d,e){this.a=d
this.b=e},
p6d:function p6d(d){this.a=d},
p6i:function p6i(d){this.a=d},
p6b:function p6b(d){this.a=d},
p6c:function p6c(d){this.a=d},
p6a:function p6a(d){this.a=d},
p62:function p62(d){this.a=d},
p63:function p63(d){this.a=d},
p64:function p64(d){this.a=d},
p65:function p65(d){this.a=d},
p61:function p61(d){this.a=d},
p66:function p66(d){this.a=d},
p67:function p67(d){this.a=d},
p5Z:function p5Z(d,e){this.a=d
this.b=e},
p6_:function p6_(d){this.a=d},
p60:function p60(d){this.a=d},
p68:function p68(d){this.a=d},
p69:function p69(d){this.a=d},
p5W:function p5W(d){this.a=d},
p5X:function p5X(d){this.a=d},
p5Y:function p5Y(d){this.a=d},
p5T:function p5T(d,e){this.a=d
this.b=e},
p5U:function p5U(d){this.a=d},
p5V:function p5V(d,e){this.a=d
this.b=e},
p5S:function p5S(d){this.a=d},
p6l:function p6l(d){this.a=d},
p6k:function p6k(){},
p6j:function p6j(d,e){this.a=d
this.b=e},
p6m:function p6m(d){this.a=d},
p6n:function p6n(d){this.a=d},
p5R:function p5R(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
fNo:function fNo(d,e){this.a=d
this.b=e},
dXU:function dXU(){},
i1C:function i1C(){},
i1D:function i1D(){},
vLA(d,e){var x
switch(d.a){case 0:x=1000
break
case 1:x=6e4
break
case 2:x=36e5
break
case 3:x=864e5
break
case 4:x=6048e5
break
case 5:x=2629746e3
break
case 6:x=31556952e3
break
default:x=null}return e*x},
wAs(d,e,f){var x,w
A:{if(D.a1t===f){x=d.egp(new K.dC(B.h9(e),B.iP(e),B.rM(e)),!0)
break A}if(D.a1u===f||D.a1v===f){x=d.cbU(new K.dC(B.h9(e),B.iP(e),B.rM(e)))
break A}if(D.aGs===f||D.bHv===f){x=d.gab()
w=d.gab()
w=E.l6(x.id,e,d.gcc(),w,d.gce())
x=w
break A}if(D.aiB===f){if(B.av(e)===1){x=d.gab()
w=d.gab()
w=E.l6(x.k2,e,d.gcc(),w,d.gce())
x=w}else{x=d.gab()
w=d.gab()
w=E.l6(x.k1,e,d.gcc(),w,d.gce())
x=w}break A}if(D.aiC===f){x=d.gab()
w=d.gab()
w=E.l6(x.k2,e,d.gcc(),w,d.gce())
x=w
break A}x=null}return x},
wAt(d,e,f){var x,w,v,u,t=(e.a-d.a)/Math.max(1,f)
for(x=0;x<19;++x){w=D.ffc[x]
v=w.a
u=w.b
if(A.vLA(v,u)>=t)return new B.r(v,u)}return new B.r(D.aiC,Math.max(1,C.i.a0(H.t9p(0,t/A.vLA(D.aiC,1),1))))},
wAr(d,e,f){var x
switch(e.a){case 0:x=B.a2(B.ar(d),B.av(d),B.aD(d),B.h9(d),B.iP(d),B.rM(d)-C.t.a4(B.rM(d),f),0)
break
case 1:x=B.a2(B.ar(d),B.av(d),B.aD(d),B.h9(d),B.iP(d)-C.t.a4(B.iP(d),f),0,0)
break
case 2:x=B.a2(B.ar(d),B.av(d),B.aD(d),B.h9(d)-C.t.a4(B.h9(d),f),0,0,0)
break
case 3:x=B.a2(B.ar(d),B.av(d),B.aD(d)-C.t.a4(B.aD(d)-1,f),0,0,0,0)
break
case 4:x=B.a2(B.ar(d),B.av(d),B.aD(d)-(B.dc(d)-1),0,0,0,0)
break
case 5:x=B.a2(B.ar(d),B.av(d)-C.t.a4(B.av(d)-1,f),1,0,0,0,0)
break
case 6:x=B.a2(B.ar(d)-C.t.a4(B.ar(d),f),1,1,0,0,0,0)
break
default:x=null}return x},
vxs(d,e,f){var x
switch(e.a){case 0:x=B.a2(B.ar(d),B.av(d),B.aD(d),B.h9(d),B.iP(d),B.rM(d)+f,0)
break
case 1:x=B.a2(B.ar(d),B.av(d),B.aD(d),B.h9(d),B.iP(d)+f,0,0)
break
case 2:x=B.a2(B.ar(d),B.av(d),B.aD(d),B.h9(d)+f,0,0,0)
break
case 3:x=B.a2(B.ar(d),B.av(d),B.aD(d)+f,0,0,0,0)
break
case 4:x=B.a2(B.ar(d),B.av(d),B.aD(d)+7*f,0,0,0,0)
break
case 5:x=B.a2(B.ar(d),B.av(d)+f,1,0,0,0,0)
break
case 6:x=B.a2(B.ar(d)+f,1,1,0,0,0,0)
break
default:x=null}return x},
a4m:function a4m(d,e){this.a=d
this.b=e},
ktM:function ktM(d,e,f,g,h){var _=this
_.c=d
_.d=e
_.e=f
_.a=g
_.b=h},
C0:function C0(d,e,f,g){var _=this
_.c=d
_.f=e
_.a=f
_.b=g},
v7Y(d,e){var x=y.S
x=new A.LI(C.z,C.N,C.N,C.q,C.yp,B.ad8(),C.va,B.ah(x,y.a),B.ah(x,y.p),C.N,B.a([],y.t),B.ah(x,y.o),B.pZ(x),d,e,B.PU(),B.ah(x,y.j))
x.fr=!0
return x},
LI:function LI(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s,t){var _=this
_.cI=d
_.dv=null
_.dF=e
_.en=f
_.at=g
_.ax=h
_.dy=_.dx=_.db=_.cy=_.cx=_.CW=_.ch=_.ay=null
_.fr=!1
_.fx=i
_.fy=j
_.k1=_.id=_.go=$
_.k4=_.k3=_.k2=null
_.ok=$
_.p1=!1
_.p2=k
_.p3=l
_.p4=null
_.R8=m
_.RG=n
_.rx=null
_.f=o
_.r=p
_.w=null
_.a=q
_.b=null
_.c=r
_.d=s
_.e=t},
vv5(d){var x=y.S
return new A.Mo(B.ah(x,y.p),B.ah(x,y.o),B.pZ(x),d,D.bwX,B.xN(),B.ah(x,y.j))},
Mo:function Mo(d,e,f,g,h,i,j){var _=this
_.ay=_.ax=_.at=null
_.ch=d
_.CW=0
_.cx=!1
_.f=e
_.r=f
_.w=null
_.a=g
_.b=null
_.c=h
_.d=i
_.e=j},
vwE(d,e,f,g){return B.jy_(d,g,e,null,f)}},D,O,P,M,Q,R,F,S,T,N
J=c[1]
B=c[0]
C=c[2]
L=c[836]
I=c[504]
G=c[507]
H=c[403]
K=c[484]
E=c[499]
A=a.updateHolder(c[372],A)
D=c[520]
O=c[466]
P=c[1186]
M=c[396]
Q=c[385]
R=c[1179]
F=c[521]
S=c[505]
T=c[519]
N=c[527]
A.d9.prototype={
gd5(){var x,w,v=this.b
A:{if(v!=null){x=isFinite(v)&&isFinite(this.a)
w=v}else{w=null
x=!1}if(x){x=w
break A}x=null
break A}return x},
i(d,e){if(e==null)return!1
return e instanceof A.d9&&e.a===this.a&&e.gd5()==this.gd5()},
gac(d){return B.aR(this.a,this.gd5(),C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
X(d){return"RawChartPoint("+B.aP(this.a)+", "+B.aP(this.gd5())+")"}}
A.dO.prototype={
i(d,e){if(e==null)return!1
return e instanceof A.dO&&e.a===this.a&&B.bq(e.b,this.b)},
gac(d){return B.aR(this.a,B.dl(this.b),C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
X(d){return"RawChartSeries("+this.a+", "+this.b.length+" points)"}}
A.c5n.prototype={
ad(){return"RawChartXAxis."+this.b}}
A.d_x.prototype={
ad(){return"RawChartPicking."+this.b}}
A.p8.prototype={
i(d,e){if(e==null)return!1
return e instanceof A.p8&&e.a===this.a&&e.b===this.b},
gac(d){return B.aR(this.a,this.b,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
X(d){return"RawChartPointRef("+this.a+", "+this.b+")"}}
A.fU.prototype={
gbpM(){var x=this.e,w=this.b,v=this.c===C.z?new B.r(x.VL(w.a),x.VL(w.c)):new B.r(x.VL(w.b),x.VL(w.d)),u=v.a,t=v.b
return u<=t?new B.r(u,t):new B.r(t,u)},
ccP(d){return A.i7i(this.x[d].b,this.gbpM())},
ce_(d){var x,w,v,u,t,s,r,q,p=this,o={},n=p.x[d].b,m=p.gbpM(),l=A.i7i(n,m),k=Math.max(0,l.a-1),j=Math.min(n.length-1,l.b+1),i=p.b,h=p.c===C.z?i.c-i.a:i.d-i.b,g=(m.b-m.a)/Math.max(1,h/2),f=B.a([],y.u)
i=y.g
o.a=B.a([],i)
o.b=o.c=null
x=new A.knL(o,p,d)
w=new A.knM(o,x)
for(v=!(j-k>h),u=k,t=null;u<=j;++u){s=n[u]
r=s.gd5()
if(r==null){w.$0()
s=o.a
if(s.length!==0)f.push(s)
o.a=B.a([],i)}else if(v)x.$1(u)
else{q=C.i.cg(s.a/g)
if(q!==t)w.$0()
s=o.c
if(s!=null){s=n[s].gd5()
s.toString
s=r<s}else s=!0
if(s)o.c=u
s=o.b
if(s!=null){s=n[s].gd5()
s.toString
s=r>s}else s=!0
if(s)o.b=u
t=q}}w.$0()
i=o.a
if(i.length!==0)f.push(i)
return f},
ja(d){var x=this,w=x.x[d.a].b[d.b],v=x.e.dw(0,w.a),u=x.f,t=w.gd5(),s=u.dw(0,t==null?u.c:t)
return x.c===C.z?new B.n(v,s):new B.n(s,v)}}
A.Ym.prototype={
gc21(){var x=this.fx
return x==null?new E.cN(1,400):x},
n(){var x=null
return new A.dBt(D.bcq,x,C.N,!1,x,!1,x,0,1,x,x,$,x,!1,!1,!1,x,!1,$,x,x)},
cz(d,e){return this.d.$2(d,e)}}
A.aw0.prototype={}
A.dBt.prototype={
gIh(){var x,w=this,v=w.d
if(v===$){x=B.hF(null,1,w)
x.dI()
x.e9$.F(0,new A.pb8(w))
w.d!==$&&B.aU()
w.d=x
v=x}return v},
gnS(){var x,w=this.x
if(w===$){x=this.a
x.toString
w=this.x=A.uUP(x.c,x.f,A.h9l(x))}return w},
gacI(){var x=this.y
if(x==null){x=this.a
x.toString
x=this.y=A.wLn(x)}return x},
gSp(){return this.a.dy},
gakt(){return this.r!=null},
UI(){return this.AN(null,null)},
a1j(d,e){this.ba6$=d
this.AN(this.aW_(d),e)},
aS(){this.b1()
this.aF2()
this.bpP()},
aB(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=this
f.aG(d)
f.aIs(d.dy)
if(B.bq(d.c,f.a.c)){x=f.a
w=d.f===x.f&&d.y===x.y&&d.z===x.z&&d.Q===x.Q}else w=!1
if(!w){x=f.gIh().x
x===$&&B.t()
f.e=f.abt(x,d)
f.f=f.bxH(x)}x=f.a
x.toString
f.x=A.uUP(x.c,x.f,A.h9l(x))
f.y=f.z=null
x=d.w
v=f.a
if(x!=v.w){f.bpV(x)
f.bpP()}else if(f.Hv$!=null)f.aN_(d.f===v.f)
if(w)return
if(d.f!==f.a.f){x=f.f
x.toString
u=f.gacI()
f.f=new A.aw0(u.a,u.b,x.c,x.d,u.e,x.f)
x=B.a([],y.c)
for(v=G.T(f.e,0,y.J),t=J.K(v.a),v=v.b,s=new G.U(t,v),r=y.P,q=y.e;s.A();){p=s.c
p=p>=0?new B.r(v+p,t.gC()):B.L(B.S())
o=p.a
n=p.b
p=B.a([],q)
for(m=G.T(n.b,0,r),l=J.K(m.a),m=m.b,k=new G.U(l,m);k.A();){j=k.c
j=j>=0?new B.r(m+j,l.gC()):B.L(B.S())
i=j.a
h=f.a.c
if(o<h.length&&i<h[o].b.length)p.push(new A.d9(h[o].b[i].a,j.b.gd5()))}x.push(new A.dO(n.a,p))}f.e=x}x=f.gIh()
v=f.c
v.toString
x.sq(E.aG(v)!==F.a_?1:0)
v=x.x
v===$&&B.t()
if(v<1){v=f.c
v.toString
E.jc(x,1,new E.o1(E.aG(v)).Ax(f.a.gc21()),L.cg,null)}g=f.r
if(g!=null){x=g.a
v=!1
if(x>=0){t=f.a.c
if(x<t.length){s=g.b
if(s>=0){x=t[x].b
x=s<x.length&&x[s].gd5()!=null}else x=v}else x=v}else x=v
x=!x}else x=!1
if(x){f.r=null
f.sP3(null)
f.Dm$=!1
$.aw.V$.push(new A.pbd(f))}},
de(){this.dU()
this.z=null},
p(){var x=this
x.bpV(x.a.w)
x.gIh().p()
x.aDE()
x.cw1()},
bxH(d){var x,w,v,u,t,s,r,q,p=this.Hv$
if(p!=null){x=p.ga_V()
w=p.gakz()
return new A.aw0(x.a,x.b,w.a,w.b,C.q2,C.q2)}v=this.gacI()
u=this.f
if(u==null||d>=1)return v
t=B.bM(u.a,v.a,d)
t.toString
s=B.bM(u.b,v.b,d)
s.toString
r=B.bM(u.c,v.c,d)
r.toString
q=B.bM(u.d,v.d,d)
q.toString
return new A.aw0(t,s,r,q,A.mS7(u.e,v.e,d),A.mS7(u.f,v.f,d))},
abt(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l
if(d>=1||this.e.length===0)return e.c
x=this.gacI()
w=C.t.G(0,x.c,x.d)
v=B.a([],y.c)
for(u=e.c,t=y.e,s=0;s<u.length;++s){r=u[s]
q=B.a([],t)
for(p=0;o=u[s].b,p<o.length;++p){n=this.e
m=s<n.length&&p<n[s].b.length?n[s].b[p]:null
l=o[p]
if(l.gd5()==null)o=l
else{o=m==null
n=o?null:m.a
if(n==null)n=l.a
n=B.bM(n,l.a,d)
n.toString
o=o?null:m.gd5()
if(o==null)o=w
o=new A.d9(n,B.bM(o,l.gd5(),d))}q.push(o)}v.push(new A.dO(r.a,q))}return v},
a5Y(d,e){var x=this.a
return A.v_8(d,e,x.f,x.r,x.ax,this.gnS().gnZ())},
ahw(d,e){var x=null,w=this.a.ay
w=w==null?x:w.$1(d)
if(w==null){w=this.a.ch
w=w==null?x:w.ev(d,e)}return w==null?C.B.cF(E.aN(d,E.aB(e.gab()),x,x),"-","\u2212"):w},
aww(d,e){var x=this.a.c[d.a],w=x.b[d.b],v=this.a5Y(w.a,e),u=w.gd5()
u.toString
return e.a6p(v,x.a,this.ahw(u,e))},
agu(d){var x,w=this,v=w.z,u=null,t=!1
if(y.G.b(v)){x=v.a
u=v.b
t=x===d}if(t)return u
if(w.gPB())u=w.dPy(d)
else{t=w.a.cy
u=t==null?w.dPz(d):t}w.z=new B.r(d,u)
return u},
dPy(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this
for(x=k.a.c,w=x.length,v=1/0,u=-1/0,t=0;t<x.length;x.length===w||(0,B.w)(x),++t){s=x[t].b
r=k.x
if(r===$){q=k.a
q.toString
r=k.x=new A.h5n(q.c,q.f,A.h9l(q))}q=k.a.w
p=A.i7i(s,r.aDQ(q==null?null:q.a))
o=p.a
n=p.b
for(m=o;m<=n;++m){l=s[m].gd5()
if(l==null)continue
v=Math.min(v,l)
u=Math.max(u,l)}}x=B.a([k.bPV(d)],y.s)
if(v<=u)x.push(d.Qp(k.ahw(v,d),k.ahw(u,d)))
return C.d.ag(x,d.gig())},
dPz(d){var x,w,v,u,t,s,r,q,p,o,n,m,l=this,k=B.ai(y.i)
for(x=l.a.c,w=x.length,v=1/0,u=-1/0,t=0;t<x.length;x.length===w||(0,B.w)(x),++t)for(s=x[t].b,r=s.length,q=0;q<s.length;s.length===r||(0,B.w)(s),++q){p=s[q]
o=p.gd5()
if(o==null)continue
k.F(0,p.a)
v=Math.min(v,o)
u=Math.max(u,o)}x=y.s
n=B.a([d.b6V(l.a.c.length)],x)
if(k.a!==0){m=B.ao(k,k.$ti.c)
C.d.jN(m)
C.d.E(n,B.a([d.ahZ(m.length),d.wZ(l.a5Y(C.d.gae(m),d),l.a5Y(C.d.gaY(m),d)),d.Qp(l.ahw(v,d),l.ahw(u,d))],x))}return C.d.ag(n,d.gig())},
BK(d,e,f){var x,w=this,v=d==null
if(v)w.Dm$=!1
x=J.H(d,w.r)
if(x&&e==w.yl$)return
w.m(new A.pb9(w,d,e))
if(x)return
x=w.a.db
if(x!=null)x.$1(d)
if(f&&!v){w.d3B(w.a.c[d.a].b[d.b].a)
v=w.c
v.toString
E.pf(v,w.aww(d,E.R(v)),!1)}},
AN(d,e){return this.BK(d,e,!1)},
aW_(a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2=this,a3=null,a4=a2.w
if(a4==null)return a3
if(a2.a.Q===D.k1)return a2.cNR(a4,a5)
x=a4.c===C.r
w=x?a5.b:a5.a
v=x?a5.a:a5.b
u=a4.e
t=u instanceof A.C0
s=t?u.eil(w):a3
if(t&&s==null)return a3
for(t=a4.f,r=a4.x,q=a3,p=1/0,o=1/0,n=0;n<a2.a.c.length;++n){m=r[n].b
l=a2.Hv$
if(l==null)k=new B.r(0,m.length-1)
else{j=l.d
i=l.e
l=l.a.x
l===$&&B.t()
h=B.bM(j.a,i.a,l)
h.toString
l=B.bM(j.b,i.b,l)
l.toString
k=A.i7i(m,new B.r(h,l))}g=k.a
f=k.b
for(e=g;e<=f;++e){l=m[e]
d=l.gd5()
if(d==null)continue
if(s!=null&&C.i.a0(l.a)!==s)continue
a0=Math.abs(u.dw(0,l.a)-w)
a1=Math.abs(t.dw(0,d)-v)
if(!(a0<p-0.5))l=a0<=p+0.5&&a1<o
else l=!0
if(l){q=new A.p8(n,e)
p=Math.min(a0,p)
o=a1}}}return q},
cNR(d,e){var x,w,v,u,t,s,r,q,p,o,n
for(x=e.a,w=e.b,v=d.x,u=null,t=1/0,s=0;s<this.a.c.length;++s){r=v[s].b
for(q=0;q<r.length;++q){if(r[q].gd5()==null)continue
p=d.ja(new A.p8(s,q))
o=p.a-x
p=p.b-w
n=o*o+p*p
if(n<t){u=new A.p8(s,q)
t=n}}}return u},
dpH(d,e){var x,w,v,u,t,s,r=this.a.c,q=d.a,p=r[q].b[d.b].a,o=q+e
for(;;){if(!(o>=0&&o<r.length))break
x=r[o].b
for(q=x.length,w=null,v=1/0,u=0;u<q;++u){t=x[u]
if(t.gd5()==null)continue
s=Math.abs(t.a-p)
if(s<v){w=new A.p8(o,u)
v=s}}if(w!=null)return w
o+=e}return null},
ap6(d,e){var x=d.a,w=this.a.c[x].b,v=d.b+e,u=w.length
for(;;){if(!(v>=0&&v<u))break
if(w[v].gd5()!=null)return new A.p8(x,v)
v+=e}return null},
aMZ(d,e){var x,w,v,u,t
for(x=d;w=this.a.c,x<w.length;++x){v=w[x].b.length
w=e?v:-1
u=e?-1:1
t=this.ap6(new A.p8(x,w),u)
if(t!=null)return t}return null},
agi(d){var x,w,v,u,t=this,s=t.r,r=s==null,q=r?null:t.ap6(s,d)
if(q!=null)return q
if(r)x=d>0?-1:t.a.c.length
else x=s.a
w=x+d
r=d>0
for(;;){if(!(w>=0&&w<t.a.c.length))break
v=t.a.c[w].b.length
u=t.ap6(new A.p8(w,r?-1:v),d)
if(u!=null)return u
w+=d}return null},
cAg(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this.a.c,i=d.a,h=j[i].b[d.b],g=h.gd5()
g.toString
for(x=j.length,w=e>0,v=h.a,u=null,t=null,s=0;s<x;++s){if(s===i)continue
r=j[s].b
for(q=r.length,p=s<i,o=s>i,n=0;n<q;++n){m=r[n]
l=m.gd5()
if(l==null||m.a!==v)continue
k=!0
if(w){if(!(l>g)){m=l===g&&o
k=m}}else if(!(l<g)){m=l===g&&p
k=m}if(k)if(t!=null)m=w?l<t:l>t
else m=!0
else m=!1
if(m){u=new A.p8(s,n)
t=l}}}return u},
YM(d){var x,w,v,u,t,s,r,q,p=this,o=null
if(p.dAB(d))return C.b2
x=p.c.l(y.I).w
w=p.a.as===C.r
v=p.r
u=d.i(0,C.cP)||d.i(0,C.dc)
t=d.i(0,C.da)||d.i(0,C.cx)
if(!d.i(0,C.da))s=u&&d.i(0,C.cP)!==(x===C.L)
else s=!0
if(d.i(0,C.hY)){if(v==null)return C.aA
p.AN(o,o)
return C.b2}else if(w?t:u){if(w)r=d.i(0,C.cx)?1:-1
else r=s?1:-1
if(v==null)q=p.aMZ(0,r<0)
else{x=p.ap6(v,r)
q=x==null?v:x}}else if(w?u:t){r=s?1:-1
if(v==null)q=p.aMZ(0,!1)
else{x=p.a.Q===D.k1?p.dpH(v,r):p.cAg(v,r)
q=x==null?v:x}}else if(d.i(0,C.ei)||d.i(0,C.eh)){x=v==null?o:v.a
if(x==null)x=0
q=p.aMZ(x,d.i(0,C.eh))}else return C.aA
if(q!=null)p.BK(q,o,!0)
return C.b2},
cJA(a9,b0){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6=this,a7=null,a8=a6.gIh().x
a8===$&&B.t()
x=a6.bxH(a8)
w=a6.c.l(y.I).w
v=w===C.L
u=a6.a
t=u.as===C.r
s=u.x.a5(w).o1(new B.z(0,0,0+a9.a,0+a9.b))
u=x.c
r=x.f
q=x.d
p=!t
if(p)o=s.d
else o=v?s.c:s.a
if(p)n=s.b
else n=v?s.a:s.c
m=new H.Jo(u-r.a,q+r.b,a7,o,n)
l=new A.pb6(a6,b0)
k=new A.pb5()
j=l.$3(m,u,q)
u=a6.a
r=u.ay
if(r!=null)i=k.$2(j,r)
else{u=u.ch
u=u==null?a7:u.aFn(j,b0)
i=u==null?j:u}u=s.c
r=s.a
q=a6.a.CW
q=q==null?a7:q.$1(i)
h=Math.min(u-r,Math.max(0,B.f8(q==null?0:q)))
if(h>0&&p){q=s.b
p=s.d
s=v!==a6.a.cx?new B.z(r,q,u-h,p):new B.z(r+h,q,u,p)}if(t)g=s.b
else g=v?s.c:s.a
if(t)f=s.d
else f=v?s.a:s.c
u=a6.a
e=u.f
A:{if(D.di===e){r=x.e
r=new H.Jo(x.a-r.a,x.b+r.b,a7,g,f)
d=r
r=u
u=d
break A}if(D.EE===e){r=x.e
q=B.Hz(C.i.a0(x.a-r.a),0,!1)
r=B.Hz(C.i.a0(x.b+r.b),0,!1)
r=new A.ktM(new B.b8(q,0,!1),new B.b8(r,0,!1),new H.Jo(q,r,a7,g,f),g,f)
d=r
r=u
u=d
break A}a0=D.eP===e
if(a0&&a6.Hv$!=null){u=x.a
a1=(f-g)/(x.b-u)
a2=g-(u+(a6.gnS().b===D.eP?0.5:0))*a1
u=a6.gnS()
r=a6.gnS()
q=a6.a
r=new A.C0(u.c,q.r,a2,a2+a1*r.c)
u=r
r=q
break A}if(a0){u=A.h9l(u)
r=a6.a
u=new A.C0(u,r.r,g,f)
break A}r=u
u=a7}a3=a6.abt(a8,r)
a4=a6.dfT(a6.r)?a6.r:a7
a5=a4==null?a7:a3[a4.a].b[a4.b]
B:{if(u instanceof A.C0&&a6.Hv$!=null){a8=a6.cEM(u,x,b0)
break B}if(u instanceof H.Jo){a8=k.$2(l.$3(u,x.a,x.b),a6.a.ax)
break B}a8=k.$2(u.Ov(b0,a6.a.z),a6.a.ax)
break B}if(a5==null)r=a7
else{r=a5.a
if(t){q=a5.gd5()
q.toString
r=new B.n(m.dw(0,q),u.dw(0,r))}else{r=u.dw(0,r)
q=a5.gd5()
q.toString
q=new B.n(r,m.dw(0,q))
r=q}}q=a6.yl$
p=a6.gaGM()
return new A.fU(a9,s,a6.a.as,w,u,m,a8,i,a3,a4,r,q,p,a6.djQ(s))},
h(d){var x,w,v,u,t=this,s=null,r=E.R(d),q=t.r,p=t.agi(1),o=t.agi(-1),n=t.a.e,m=q==null?t.agu(r):t.aww(q,r),l=t.a.as,k=p==null,j=k?s:new A.pba(t,p),i=o==null,h=i?s:new A.pbb(t,o)
k=k?s:t.aww(p,r)
i=i?s:t.aww(o,r)
x=t.a
w=x.dx
x=x.at
v=t.e0N(r)
u=t.a.w==null?s:t.gdc0()
return t.eo5(!1,new G.aa(new A.pbc(t,r),s),l,u,x,n,v,k,t.gYL(),j,h,w,i,m)}}
A.Fz.prototype={
i(d,e){var x=this
if(e==null)return!1
return e instanceof A.Fz&&e.a==x.a&&e.b==x.b&&e.c==x.c&&e.d==x.d},
gac(d){var x=this
return B.aR(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
X(d){var x,w,v,u=this
A:{x=u.c
if(x!=null){w="RawChartRange.last("+(x==null?B.pS(x):x)+")"
break A}v=u.d
if(v!=null){w="RawChartRange.lastSpan("+B.aP(v==null?B.kX(v):v)+")"
break A}w="RawChartRange("+B.aP(u.a)+", "+B.aP(u.b)+")"
break A}return w}}
A.h5n.prototype={
gnZ(){var x,w=this,v=w.d
if(v===$){x=A.vZ1(w.a)
w.d!==$&&B.aU()
w.d=x
v=x}return v},
gOB(){var x,w=this,v=w.e
if(v===$){x=w.d0M()
w.e!==$&&B.aU()
w.e=x
v=x}return v},
d0M(){var x,w,v,u,t,s,r,q,p,o,n
if(this.b===D.eP){x=B.a([],y.n)
for(w=this.c,v=0;v<w;++v)x.push(v)
return x}x=y.n
w=B.a([],x)
for(u=this.a,t=u.length,s=0;s<u.length;u.length===t||(0,B.w)(u),++s)for(r=u[s].b,q=r.length,p=0;p<r.length;r.length===q||(0,B.w)(r),++p){o=r[p].a
if(isFinite(o))w.push(o)}C.d.jN(w)
x=B.a([],x)
for(u=G.T(w,0,y.i),t=J.K(u.a),u=u.b,r=new G.U(t,u);r.A();){q=r.c
q=q>=0?new B.r(u+q,t.gC()):B.L(B.S())
v=q.a
n=q.b
if(v===0||n!==w[v-1])x.push(n)}return x},
guD(){var x,w,v,u=this.gOB()
if(u.length===0)u=R.rT
else{x=C.d.gae(u)
w=this.b===D.eP
v=w?0.5:0
u=C.d.gaY(u)
w=w?0.5:0
w=new B.r(x-v,u+w)
u=w}return u},
gaua(){if(this.b===D.eP)var x=5
else{x=this.gnZ()
x=isFinite(x)?x*4:0}return x},
aDQ(d){var x,w,v,u,t,s,r,q,p,o,n=this
if(d==null||n.gOB().length===0)return n.guD()
x=n.guD()
w=x.b
A:{v=d.c
if(v!=null){u=v==null?B.pS(v):v
t=n.gOB()
t=t[Math.max(0,t.length-u)]
t=new B.r(t-(n.b===D.eP?0.5:0),w)
break A}s=d.d
if(s!=null){r=s==null?B.kX(s):s
t=new B.r(Math.max(x.a,w-r),w)
break A}t=d.a
t.toString
q=n.b===D.eP
p=q?0.5:0
o=d.b
o.toString
q=q?0.5:0
q=new B.r(t-p,o+q)
t=q
break A}return t},
aml(d,e){var x,w,v,u,t,s,r,q,p,o=this,n=null,m={}
m.a=null
x=m.a=d.a
w=d.b
v=o.guD()
u=v.b
t=w-x
s=t*0.000001
if(x<=v.a+s&&w>=u-s)return n
if(!e||w<u-s){m=o.b===D.eP
t=m?0.5:0
m=m?0.5:0
return new A.Fz(x+t,w-m,n,n)}r=o.b
if(r===D.EE)return new A.Fz(n,n,n,C.i.cm(t))
t=o.gOB()
q=A.i7c(t.length,new A.oWs(m,o,s))
p=t[q]
m=m.a
return p<=m+(r===D.eP?0.5:0)+s?new A.Fz(n,n,t.length-q,n):new A.Fz(n,n,n,w-m)},
bf5(d){return this.aml(d,!1)},
cj0(d,e,f,g){var x=d.a,w=d.b-x,v=Math.max(w/e,Math.min(this.gaua(),w))
if(g==null)g=(f-x)/w
return this.b5w(new B.r(f-g*v,f+(1-g)*v),d)},
cj_(d,e,f){return this.cj0(d,e,f,null)},
ET(d,e){return this.b5w(new B.r(d.a+e,d.b+e),d)},
aJ2(d,e){var x=d.b,w=d.a,v=(x-w)*0.000001
return e?x<this.guD().b-v:w>this.guD().a+v},
b5w(d,e){var x,w=Math.min(this.guD().a,e.a),v=Math.max(this.guD().b,e.b),u=d.a,t=d.b-u
if(t>=v-w)return new B.r(w,v)
x=C.i.G(u,w,v-t)
return new B.r(x,x+t)},
vi(d){var x=this.gOB()
return new B.r(A.i7c(x.length,new A.oWq(this,d)),A.i7c(x.length,new A.oWr(this,d))-1)}}
A.qyu.prototype={
ga_V(){var x=this.d,w=this.e,v=this.a.x
v===$&&B.t()
return A.mS7(x,w,v)},
gakz(){var x=this.f,w=this.r,v=this.b.x
v===$&&B.t()
return A.mS7(x,w,v)},
cea(d,e){var x=this,w=e==null
if(!w&&d.i(0,x.e))return
x.d=w?d:x.ga_V()
x.e=d
x.bpS(x.a,e)},
a7R(d,e){var x=this
if(d.i(0,x.r))return
x.f=e==null?d:x.gakz()
x.r=d
x.bpS(x.b,e)},
bpS(d,e){var x=e==null
d.sq(x?1:0)
if(!x)E.jc(d,1,e,L.cg,0)},
p(){this.a.p()
this.b.p()
this.c.p()}}
A.ckG.prototype={
ad(){return"_Hand."+this.b}}
A.bKs.prototype={
gc4u(){var x=this,w=x.cbe$
return w===$?x.cbe$=new O.cgb(x.gd5S(),x.gcJD(),x.gdno(),x.gdhz(),P.a1c,C.a0):w},
guy(){var x=this.gnS(),w=this.a.w
return x.aDQ(w==null?null:w.a)},
gPB(){var x,w=this
if(w.a.w!=null)x=w.gnS().aJ2(w.guy(),!0)||w.gnS().aJ2(w.guy(),!1)
else x=!1
return x},
dfT(d){var x,w,v,u,t,s=this.Hv$
if(s==null||d==null)return!0
x=this.a.c[d.a].b[d.b].a
w=s.ga_V()
v=w.a
u=w.b
t=(u-v)*0.000001
return x>=v-t&&x<=u+t},
bpP(){var x,w,v,u=this,t={},s=u.a.w
if(s==null)return
s.w.push(u)
s.ar(u.ga2L())
s.x.ar(u.gbzM())
x=u.guy()
w=u.bDx(x)
if(w==null)w=new B.r(u.gacI().c,u.gacI().d)
v=u.Hv$=A.vKj(u,new A.p6f(u),x,w)
t.a=0
w=v.c
w.dI()
w.e9$.F(0,new A.p6g(t,u,v))
w.dI()
w=w.ie$
w.b=!0
w.a.push(new A.p6h(t,u))},
bpV(d){var x=this,w=x.ba9$
if(w!=null)w.bn()
w=x.baa$
if(w!=null)w.bn()
if(d==null)return
x.gc4u().p()
C.d.aq(d.w,x)
d.a9(x.ga2L())
d.x.a9(x.gbzM())
if(x.a0b$){x.a0b$=!1
d.bGS()}w=x.Hv$
if(w!=null)w.p()
x.Hv$=null},
gbWF(){var x=this.c
x.toString
if(E.aG(x)!==F.a_)x=null
else{x=this.c
x.toString
x=new E.o1(E.aG(x)).Ax(this.a.gc21())}return x},
aN_(d){var x,w=this,v=!d||w.a.w.x.a,u=w.Hv$
u.toString
x=w.guy()
u.cea(x,v?null:w.gbWF())
w.bzN()},
apT(){return this.aN_(!0)},
bzN(){var x,w,v,u,t=this,s=t.Hv$
s.toString
x=!t.a.w.x.a
if(x)t.z=null
w=t.bDx(t.guy())
if(w==null)return
if(x)return s.a7R(w,t.gbWF())
v=s.r
x=t.a
x.toString
u=A.uUT(x,Math.min(v.a,w.a),Math.max(v.b,w.b))
x=t.c
x.toString
x=E.aG(x)!==F.a_?null:$.wes()
s.a7R(new B.r(u.c,u.d),x)},
bDx(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f={}
f.a=1/0
f.b=-1/0
x=new A.p6d(f)
for(w=this.a.c,v=w.length,u=d.a,t=d.b,s=0;s<w.length;w.length===v||(0,B.w)(w),++s){r=w[s].b
q=A.i7i(r,d)
p=q.a
o=q.b
for(n=p;n<=o;++n)x.$1(r[n].gd5())
if(this.a.f===D.eP)continue
for(m=[new B.r(u,p),new B.r(t,o+1)],l=0;l<2;++l){k=m[l]
n=k.b
if(n<1||n>=r.length)continue
j=r[n-1]
i=r[n]
if(j.gd5()==null||i.gd5()==null||j.a===i.a)continue
h=j.a
x.$1(B.bM(j.gd5(),i.gd5(),(k.a-h)/(i.a-h)))}}w=f.a
v=f.b
if(w>v)return null
u=this.a
u.toString
g=A.uUT(u,w,v)
return new B.r(g.c,g.d)},
dwd(){var x=this
if(x.ba7$||x.yl$!==C.dB)return
x.ba7$=!0
$.aw.V$.push(new A.p6i(x))},
gYb(){var x,w=this.w,v=w==null?null:w.b
if(v==null)v=C.dL
if(this.a.as===C.r)return new B.r(v.b,v.d)
w=v.c
x=v.a
return this.c.l(y.I).w===C.L?new B.r(w,x):new B.r(x,w)},
Kp(d){var x=this.gYb(),w=x.a,v=x.b,u=this.guy(),t=u.a
if(w===v)return t
return t+(d-w)/(v-w)*(u.b-t)},
asR(d){var x=this
return x.gnS().aJ2(x.guy(),x.Kp(0)-x.Kp(d)>0)},
b_y(d){var x,w=this,v=w.a.w
v.toString
x=w.gnS().bf5(w.gnS().ET(w.guy(),w.Kp(0)-w.Kp(d)))
v.sq(x)
return x},
ath(){var x,w=this,v=w.Hv$
v.c.d3()
if(w.a0b$)return
w.a0b$=!0
x=w.a.w
x.x.sq(!0)
x.sq(w.gnS().bf5(v.ga_V()))},
Pa(){var x,w=this
if(!w.a0b$)return
w.a0b$=!1
x=w.a.w
x.toString
x.sq(w.gnS().aml(w.guy(),!0))
x.x.sq(!1)
w.aZr()},
apW(){this.ath()
if(this.yl$!==C.dB)this.AN(null,null)},
dnp(d){this.ath()
this.b_y(d)},
bGU(d){var x,w=this
if(!(Math.abs(d)<50)){x=w.c
x.toString
x=E.aG(x)!==F.a_}else x=!0
if(x)return w.Pa()
w.ath()
w.Hv$.c.o9(B.jc0(0.135,0,d,0,D.iJy))},
c5o(d,e,f){var x,w,v,u,t,s,r,q=this
q.apW()
x=q.gYb()
w=x.a
v=x.b
if(w===v)return
u=q.a.w
u.toString
t=q.gnS()
s=q.gnS()
r=q.guy()
u.sq(t.bf5(s.cj0(r,d,q.Kp(f==null?e:f),(e-w)/(v-w))))},
c5n(d,e){return this.c5o(d,e,null)},
aAU(d){var x=this,w=x.guy(),v=w.a,u=w.b,t=x.r,s=t==null?null:x.a.c[t.a].b[t.b].a,r=s!=null&&s>=v&&s<=u?s:(v+u)/2
x.aSw(x.gnS().cj_(x.guy(),d,r))},
aSw(d){var x=this.a.w
x.toString
x.sq(this.gnS().aml(d,!0))
this.aZr()},
d3B(d){var x,w,v,u,t,s,r=this
if(!r.gPB())return
x=r.guy()
w=x.a
v=x.b
u=(v-w)/10
if(d<w+(r.gnS().b===D.eP?0.5:0))t=d-u-w
else t=d>v-(r.gnS().b===D.eP?0.5:0)?d+u-v:0
if(t===0)return
s=r.a.w
s.toString
s.sq(r.gnS().aml(r.gnS().ET(r.guy(),t),!0))},
dc1(d){var x,w,v,u=this,t=null,s=u.a,r=s.at,q=r===F.bU||r===F.aA4
s=s.w.a
x=y.w
w=y.T
v=B.ah(x,w)
if(q)v.Y(0,C.v6,new B.fW(new A.p62(u),new A.p63(u),y.f))
if(r!==D.aA6)v.E(0,B.bx([D.bC3,new B.fW(new A.p64(u),new A.p65(u),y.C),D.bBQ,new B.fW(new A.p66(u),new A.p67(u),y.U)],x,w))
if(u.gbxz()&&u.gPB())v.Y(0,C.Fm,new B.fW(new A.p68(u),new A.p69(u),y.h))
return new E.kd(s,u.gdY2(),B.fi(C.cW,new B.tf(d,v,C.au,!0,t),t,t,t,t,t,new A.p6a(u),new A.p6b(u),new A.p6c(u),u.gdK1(),t),t,y.y)},
gbxz(){var x=this.a.at
return x===F.bU||x===F.aA5},
cIH(d,e){var x,w=this
A:{if(C.dB===e){x=!0
break A}if(C.jw===e){x=w.a.as===C.z&&w.asR(d)
break A}if(w.gbxz())x=!w.gPB()||w.asR(d)
else x=!1
break A}return x},
aMY(d,e){var x,w=this,v=d==null?C.bP:d
if(v===C.dB){if(w.gPB()){x=w.w
x=x!=null&&w.bGh(x).j(0,e)}else x=!1
x=!x}else x=!1
if(x){w.R6$=D.bFh
w.m(new A.p5T(w,e))}else if(w.gPB()){w.m(new A.p5U(w))
w.apW()}else{w.R6$=D.bFg
w.b12(e,v)}},
cJy(d){var x,w=this,v=d.b
switch(w.R6$){case D.ahr:x=d.d
x=w.a.as===C.z?x.a:x.b
w.ath()
w.b_y(x)
break
case D.bFg:w.aSv(v)
break
case D.bFh:w.m(new A.p5V(w,v))
w.ba6$=v
w.AN(w.aW_(v),C.dB)
break
case null:case void 0:break}},
bpL(d){var x,w,v,u,t,s,r,q,p=this,o=p.R6$,n=p.a0c$
if(o==null)return
p.m(new A.p5S(p))
switch(o.a){case 1:p.bGU(d)
break
case 0:p.acN()
break
case 2:x=n.a
w=n.b
if(Math.abs(x-w)<8)return
v=p.gnS()
u=p.Kp(p.avf(x))
t=p.Kp(p.avf(w))
s=Math.min(u,t)
r=Math.max(u,t)
if(v.b===D.eP){u=C.i.a0(s)
s=u-0.5
u=C.i.a0(r)
r=u+0.5}q=Math.max(0,v.gaua()-(r-s))/2
p.aSw(v.b5w(new B.r(s-q,r+q),v.guD()))
break}},
dY3(d){var x=this,w=x.R6$
x.m(new A.p6l(x))
if(w!==D.ahr)return
x.a.w.sq(d)
x.Pa()},
avf(d){var x=this.gYb(),w=x.a,v=x.b
return C.i.G(d,Math.min(w,v),Math.max(w,v))},
djQ(d){var x,w,v=this,u=v.a0c$
if(u==null)return null
x=v.avf(u.a)
w=v.avf(u.b)
return v.a.as===C.z?new B.z(Math.min(x,w),d.b,Math.max(x,w),d.d):new B.z(d.a,Math.min(x,w),d.c,Math.max(x,w))},
bGh(d){var x,w,v=d.b,u=d.a
if(d.c===C.z)return new B.z(v.a,v.d,v.c,u.b)
x=v.b
w=v.d
return d.d===C.L?new B.z(v.c,x,u.a,w):new B.z(0,x,v.a,w)},
dxE(d,e){var x=this,w=x.bOw(e)
x.c5o(d,w,x.ba8$)
x.ba8$=w},
bOw(d){var x=this.c.gb6()
x.toString
x=y.x.a(x).iN(d)
return this.a.as===C.z?x.a:x.b},
dSN(d){var x,w,v=this
if(d.c!==C.dB)return v.bQd(d)
x=v.ba9$
w=x==null?null:x.b!=null
if(w!==!0){v.ba9$=B.f3(C.aI,new A.p6k())
return}x.bn()
v.b_C()},
b_C(){if(!this.gPB())return
this.a.w.clz()
this.aZr()},
dK2(d){var x,w,v,u=$.fk.eE$
u===$&&B.t()
A:{if(y.X.b(d)){x=d.gp5()
u=x
break A}w=!1
if(y.Q.b(d)){v=d.gAt()
u=u.a
w=B.ap(u).k("aS<2>")
u=new B.aS(u,w).j(0,C.eL)||new B.aS(u,w).j(0,C.eW)||new B.aS(u,w).j(0,C.fh)||new B.aS(u,w).j(0,C.fr)}else{u=w
v=null}if(u){u=Math.exp(-v.b/400)
break A}u=null
break A}if(u==null){if(this.a.as===C.z)this.gc4u().baM(d)
return}$.mK.bX$.Gh(d,new A.p6j(this,u))},
dAB(d){var x,w,v,u,t,s=this,r=s.a
if(r.w==null)return!1
if(r.as===C.r)x=D.hQm
else x=s.c.l(y.I).w===C.L?D.hQn:D.hQo
w=x.a
if(d.i(0,C.abR)||d.i(0,C.axJ)||d.i(0,C.Yi))s.aAU(2)
else if(d.i(0,C.abS)||d.i(0,C.Yj))s.aAU(0.5)
else if(d.i(0,C.abT)||d.i(0,C.Yk))s.b_C()
else{if(d.i(0,w)||d.i(0,x.b)){r=$.fk.eE$
r===$&&B.t()
r=r.a
v=B.ap(r).k("aS<2>")
r=new B.aS(r,v).j(0,C.eM)||new B.aS(r,v).j(0,C.eX)}else r=!1
if(r){u=s.guy()
r=s.gnS()
v=s.guy()
t=d.i(0,w)?4:-4
s.aSw(r.ET(v,(u.b-u.a)/t))}else return!1}return!0},
e0N(d){var x=this,w=null,v=y.D,u=y.M,t=B.ah(v,u)
if(x.a.w!=null&&!x.gnS().cj_(x.guy(),2,x.guy().a).i(0,x.guy()))t.Y(0,new B.jh(d.gq_(),w,w),new A.p6m(x))
if(x.gPB())t.E(0,B.bx([new B.jh(d.gq0(),w,w),new A.p6n(x),new B.jh(d.gaHK(),w,w),x.gdJy()],v,u))
return t},
aZr(){var x,w=this.c
w.toString
x=this.bPV(E.R(w))
if(x.length!==0){w=this.c
w.toString
E.pf(w,x,!1)}},
bPV(d){var x,w,v=this,u=v.gnS().vi(v.guy()),t=u.a,s=u.b
if(s<t)return""
x=v.gnS().gOB()
w=v.a5Y(x[t],d)
return s===t?w:d.wZ(w,v.a5Y(x[s],d))},
cEM(d,e,f){var x,w,v={}
v.a=null
x=this.gnS().vi(new B.r(e.a,e.b))
w=x.a
v.a=w
return new A.fNo(x.b-w+1,new A.p5R(v,this,d,f))},
$il:1}
A.fNo.prototype={
gaf(d){return this.a},
saf(d,e){B.L(B.nV("the ticks are read only"))},
t(d,e){return this.b.$1(A.vwE(e,this,null,this.a))},
Y(d,e,f){return B.L(B.nV("the ticks are read only"))}}
A.dXU.prototype={
cv(){this.cL()
this.cN()
this.hX()},
p(){var x=this,w=x.c_$
if(w!=null)w.a9(x.ghT())
x.c_$=null
x.P()}}
A.i1C.prototype={}
A.i1D.prototype={}
A.a4m.prototype={
ad(){return"_Unit."+this.b}}
A.ktM.prototype={
dw(d,e){return this.e.dw(0,e)},
VL(d){return this.e.VL(d)},
Ov(d,e){var x,w,v,u=this.c,t=this.d,s=A.wAt(u,t,e),r=s.a,q=s.b,p=B.a([],y.H),o=A.wAr(u,r,q)
if(o.h4(u))o=A.vxs(o,r,q)
u=this.e
x=t.a
t=t.b
for(;;){w=o.a
if(w<=x)v=w===x&&o.b>t
else v=!0
if(!(!v&&p.length<1000))break
p.push(new I.eY(w,u.dw(0,w),A.wAs(d,o,r),null))
o=A.vxs(o,r,q)}return p},
X(d){var x=this
return"RawTimeScale("+x.c.X(0)+"\u2013"+x.d.X(0)+" \u2192 "+B.aP(x.a)+"\u2013"+B.aP(x.b)+")"}}
A.C0.prototype={
glF(){return(this.b-this.a)/Math.max(1,this.c-0.1+0.1)},
gEl(){return Math.abs(this.glF()*0.9)},
gbq5(){return this.a+this.glF()*0.05},
dw(d,e){var x=this
return x.gbq5()+x.glF()*e+J.kq(x.glF())*x.gEl()/2},
VL(d){var x=this
if(x.glF()===0)return 0
return(d-x.gbq5()-J.kq(x.glF())*x.gEl()/2)/x.glF()},
eil(d){var x,w=this,v=w.c
if(v===0||w.glF()===0)return null
x=C.i.a0(w.VL(d))
if(x<0||x>=v)return null
return Math.abs(w.dw(0,x)-d)<=Math.abs(w.glF())/2?x:null},
Ov(d,e){var x,w,v,u,t,s,r,q,p,o,n=this,m=B.a([],y.H)
for(x=n.c,w=n.f,v=w!=null,u=n.a,t=0;t<x;++t){s=n.glF()
r=n.glF()
q=J.kq(n.glF())
p=n.glF()
if(v&&t<w.length)o=w[t]
else{o=E.aN(t+1,E.aB(d.gab()),null,null)
o=B.uS(o,"-","\u2212",0)}m.push(new I.eY(t,u+s*0.05+r*t+q*Math.abs(p*0.9)/2,o,null))}return m},
X(d){return"RawBandScale("+this.c+" bands, "+B.aP(this.a)+"\u2013"+B.aP(this.b)+")"}}
A.LI.prototype={
wu(d){this.dF=this.en=d.glh()
this.aoE(d)},
a60(d){this.dF=this.en=C.N
this.cob(d)},
uL(d){if(y.A.b(d))this.en=d.glh()
if(y._.b(d))this.en=d.gaFB()
this.aKu(d)},
a82(d,e){var x=this,w=x.en.ba(0,x.dF),v=w.a,u=w.b,t=x.cI===C.z?new B.r(v,u):new B.r(u,v),s=t.a
v=Math.abs(s)
u=!1
if(v>B.K_(d,x.b))if(v>=Math.abs(t.b)){v=x.dv
v=v==null?null:v.$2(s,d)
if(v==null)v=!0}else v=u
else v=u
return v}}
A.Mo.prototype={
wu(d){var x,w=this
if(w.cx||w.ch.a===2)return
w.OV(d)
x=w.ch
x.Y(0,d.gfA(),d.geb())
if(x.a<2)return
w.CW=w.garo()
w.a5(C.o3)
x=w.at
if(x!=null)x.$1(w.gbnH())},
gbnH(){var x=this.ch,w=B.ap(x).k("aS<2>")
return new B.aS(x,w).gae(0).aF(0,new B.aS(x,w).gaY(0)).j2(0,2)},
VD(d){},
garo(){var x=this.ch,w=B.ap(x).k("aS<2>")
return new B.aS(x,w).gae(0).ba(0,new B.aS(x,w).gaY(0)).gf6()},
uL(d){var x,w,v=this
if(y.A.b(d)){x=v.ch
x.Y(0,d.gfA(),d.geb())
if(x.a===2&&!v.cx&&v.garo()>20&&v.CW>20){w=v.ax
if(w!=null)w.$2(v.garo()/v.CW,v.gbnH())}if(x.a===2)v.CW=v.garo()}else if(y.E.b(d)||y.v.b(d))if(!v.cx){x=v.ch.a
v.cx=!0
v.a5(C.np)
if(x===2){x=v.ay
if(x!=null)x.$0()}}v.SC(d)},
vv(d){return this.cx=!0},
FG(d){this.ch.bV(0)
this.cx=!1}}
var z=a.updateTypes(["~()","~(p)","~(hy)","fB(bE)","v(v,dO)","a_<eY>(Jo,p,p)","a_<eY>(a_<eY>,j(p)?)","~({glides:y})","y(p)","b(b)","y(p,ty)","~(ox)","~(Fz?)","~(p,n)","~(z1)","~(xc)","Mo()","~(Mo)","LI()","~(LI)","eY(v)"])
A.knL.prototype={
$1(d){return this.a.a.push(this.b.ja(new A.p8(this.c,d)))},
$S:2}
A.knM.prototype={
$0(){var x,w,v=this.a,u=v.c
if(u==null)return
x=this.b
w=v.b
w.toString
x.$1(Math.min(u,w))
u=v.c
w=v.b
if(u!=w){u.toString
w.toString
x.$1(Math.max(u,w))}v.c=v.b=null},
$S:0}
A.pb8.prototype={
$0(){return this.a.m(new A.pb7())},
$S:0}
A.pb7.prototype={
$0(){},
$S:0}
A.pbd.prototype={
$1(d){var x=this.a
if(x.c!=null&&x.r==null){x=x.a.db
if(x!=null)x.$1(null)}},
$S:1}
A.pb3.prototype={
$2(d,e){return Math.max(d,e.b.length)},
$S:z+4}
A.pb4.prototype={
$4(d,e,f,g){var x=(g-f)*0.05
return new B.r(Math.max(0,x-(d-f)),Math.max(0,x-(g-e)))},
$S:2116}
A.pb9.prototype={
$0(){var x=this.a,w=this.b
x.r=w
x.sP3(w==null?null:this.c)},
$S:0}
A.pb6.prototype={
$3(d,e,f){var x=d.c===e&&d.d===f?d:new H.Jo(e,f,null,d.dw(0,e),d.dw(0,f))
return x.Ov(this.b,this.a.a.z)},
$S:z+5}
A.pb5.prototype={
$2(d,e){var x,w,v,u,t
if(e==null)x=d
else{x=B.a([],y.H)
for(w=d.length,v=0;v<d.length;d.length===w||(0,B.w)(d),++v){u=d[v]
t=u.a
x.push(new I.eY(t,u.b,e.$1(t),u.d))}}return x},
$S:z+6}
A.pba.prototype={
$0(){return this.a.BK(this.b,null,!0)},
$S:0}
A.pbb.prototype={
$0(){return this.a.BK(this.b,null,!0)},
$S:0}
A.pbc.prototype={
$2(d,e){var x,w,v,u,t,s,r,q=null,p=e.b
p=isFinite(p)?p:300
x=e.d
x=isFinite(x)?x:p/2
w=this.a
v=w.w=w.cJA(new B.F(p,x),this.b)
u=w.a.cz(d,v)
t=v.a
if(w.a.w==null)w=u
else{s=B.a([u],y.F)
if(w.gPB()){r=w.R6$===D.ahr
w=r?new B.z(0,0,0+t.a,0+t.b):w.bGh(v)
s.push(E.lQ(B.bT(q,r?N.hJ:N.eH,C.dX,q,q,q,q,!1),q,w))}w=new B.a6(C.H,q,C.c1,C.u,s,q)}return S.eO(w,q,t)},
$S:48}
A.oWs.prototype={
$1(d){var x=this.b,w=x.gOB()[d],v=this.a.a
return w>=v+(x.b===D.eP?0.5:0)-this.c},
$S:24}
A.oWq.prototype={
$1(d){return this.a.gOB()[d]>=this.b.a},
$S:24}
A.oWr.prototype={
$1(d){return this.a.gOB()[d]>this.b.b},
$S:24}
A.t_u.prototype={
$1(d){return this.a[d].a>=this.b.a},
$S:24}
A.t_v.prototype={
$1(d){return this.a[d].a>this.b.b},
$S:24}
A.p6f.prototype={
$0(){var x=this.a
x.m(new A.p6e())
x.dwd()},
$S:0}
A.p6e.prototype={
$0(){},
$S:0}
A.p6g.prototype={
$0(){var x,w,v=this,u=v.c.c,t=u.x
t===$&&B.t()
x=v.a
w=t-x.a
x.a=t
if(w===0||!v.b.a0b$)return
t=v.b
t.b_y(w)
if(t.asR(w))return
u.d3()
t.Pa()},
$S:0}
A.p6h.prototype={
$1(d){if(d===C.e8)this.b.Pa()
if(d===C.jd)this.a.a=0},
$S:94}
A.p6d.prototype={
$1(d){var x
if(d==null)return
x=this.a
x.a=Math.min(x.a,d)
x.b=Math.max(x.b,d)},
$S:147}
A.p6i.prototype={
$1(d){var x=this.a,w=x.ba7$=!1
if(x.c!=null?x.yl$===C.dB:w)x.AN(x.aW_(x.ba6$),C.dB)},
$S:1}
A.p6b.prototype={
$1(d){return this.a.ajS$=1},
$S:536}
A.p6c.prototype={
$1(d){var x,w,v,u=this.a
if(d.gp5()===u.ajS$)return
x=d.gp5()
w=u.ajS$
v=d.glh()
v=u.a.as===C.z?v.a:v.b
u.c5n(x/w,v)
u.ajS$=d.gp5()},
$S:800}
A.p6a.prototype={
$1(d){var x=this.a
if(x.ajS$!==1)x.Pa()},
$S:2117}
A.p62.prototype={
$0(){return B.JH(B.xN(),this.a,-1,-1,null)},
$S:241}
A.p63.prototype={
$1(d){return d.a1=this.a.gdSM()},
$S:215}
A.p64.prototype={
$0(){return A.vv5(this.a)},
$S:z+16}
A.p65.prototype={
$1(d){var x=this.a
d.at=new A.p61(x)
d.ax=x.gdxD()
d.ay=x.gapS()
return d},
$S:z+17}
A.p61.prototype={
$1(d){var x=this.a
x.ba8$=x.bOw(d)
x.apW()},
$S:221}
A.p66.prototype={
$0(){return A.v7Y(this.a,null)},
$S:z+18}
A.p67.prototype={
$1(d){var x=this.a
d.cI=x.a.as
d.dv=x.gcIG()
d.ch=new A.p5Z(x,d)
d.CW=x.gcJx()
d.cx=new A.p6_(x)
d.cy=new A.p60(x)
return d},
$S:z+19}
A.p5Z.prototype={
$1(d){return this.a.aMY(d.d,this.b.dF)},
$S:74}
A.p6_.prototype={
$1(d){var x=this.a,w=d.c.a
return x.bpL(x.a.as===C.z?w.a:w.b)},
$S:68}
A.p60.prototype={
$0(){return this.a.bpL(0)},
$S:0}
A.p68.prototype={
$0(){return B.a7G(null,this.a,C.aI,null,F.bx2)},
$S:315}
A.p69.prototype={
$1(d){var x=this.a
d.p3=new A.p5W(x)
d.p4=new A.p5X(x)
d.RG=new A.p5Y(x)
return d},
$S:299}
A.p5W.prototype={
$1(d){return this.a.b12(d.b,C.bP)},
$S:390}
A.p5X.prototype={
$1(d){return this.a.aSv(d.b)},
$S:612}
A.p5Y.prototype={
$1(d){return this.a.acN()},
$S:450}
A.p5T.prototype={
$0(){var x=this.a,w=this.b,v=x.a.as===C.z,u=v?w.a:w.b
return x.a0c$=new B.r(u,v?w.a:w.b)},
$S:0}
A.p5U.prototype={
$0(){return this.a.R6$=D.ahr},
$S:0}
A.p5V.prototype={
$0(){var x=this.a,w=x.a0c$.a,v=this.b
return x.a0c$=new B.r(w,x.a.as===C.z?v.a:v.b)},
$S:0}
A.p5S.prototype={
$0(){var x=this.a
return x.R6$=x.a0c$=null},
$S:0}
A.p6l.prototype={
$0(){var x=this.a
return x.R6$=x.a0c$=null},
$S:0}
A.p6k.prototype={
$0(){},
$S:0}
A.p6j.prototype={
$1(d){var x=this.a,w=d.glh()
w=x.a.as===C.z?w.a:w.b
x.c5n(this.b,w)
w=x.baa$
if(w!=null)w.bn()
x.baa$=B.f3(C.aL,x.gapS())},
$S:227}
A.p6m.prototype={
$0(){return this.a.aAU(2)},
$S:0}
A.p6n.prototype={
$0(){return this.a.aAU(0.5)},
$S:0}
A.p5R.prototype={
$1(d){var x=this,w=x.a.a+d
return new I.eY(w,x.c.dw(0,w),x.b.a5Y(w,x.d),null)},
$S:z+20};(function aliases(){var x=A.dXU.prototype
x.cw1=x.p})();(function installTearOffs(){var x=a._instance_1u,w=a.installInstanceTearOff,v=a._instance_0u,u=a._instance_2u
x(A.dBt.prototype,"gYL","YM",3)
var t
w(t=A.bKs.prototype,"ga2L",0,0,null,["$1$glides","$0"],["aN_","apT"],7,0,0)
v(t,"gbzM","bzN",0)
x(t,"gd5S","asR",8)
v(t,"gapS","Pa",0)
v(t,"gcJD","apW",0)
x(t,"gdno","dnp",1)
x(t,"gdhz","bGU",1)
x(t,"gdc0","dc1",9)
u(t,"gcIG","cIH",10)
x(t,"gcJx","cJy",11)
x(t,"gdY2","dY3",12)
u(t,"gdxD","dxE",13)
x(t,"gdSM","dSN",14)
v(t,"gdJy","b_C",0)
x(t,"gdK1","dK2",15)
x(A.LI.prototype,"gEJ","uL",2)
x(A.Mo.prototype,"gEJ","uL",2)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inheritMany,u=a.inherit
v(B.ae,[A.d9,A.dO,A.p8,A.fU,A.aw0,A.Fz,A.h5n,A.qyu,A.bKs])
v(B.fr,[A.c5n,A.d_x,A.ckG,A.a4m])
v(B.de,[A.knL,A.pbd,A.pb4,A.pb6,A.oWs,A.oWq,A.oWr,A.t_u,A.t_v,A.p6h,A.p6d,A.p6i,A.p6b,A.p6c,A.p6a,A.p63,A.p65,A.p61,A.p67,A.p5Z,A.p6_,A.p69,A.p5W,A.p5X,A.p5Y,A.p6j,A.p5R])
v(B.e7,[A.knM,A.pb8,A.pb7,A.pb9,A.pba,A.pbb,A.p6f,A.p6e,A.p6g,A.p62,A.p64,A.p66,A.p60,A.p68,A.p5T,A.p5U,A.p5V,A.p5S,A.p6l,A.p6k,A.p6m,A.p6n])
u(A.Ym,B.k)
u(A.dXU,B.l)
u(A.i1C,A.dXU)
u(A.i1D,A.i1C)
u(A.dBt,A.i1D)
v(B.e5,[A.pb3,A.pb5,A.pbc])
u(A.fNo,B.ec)
v(H.eGa,[A.ktM,A.C0])
u(A.LI,B.Df)
u(A.Mo,B.ahz)
x(A.dXU,B.i_)
w(A.i1C,E.axi)
w(A.i1D,A.bKs)})()
B.cx(b.typeUniverse,JSON.parse('{"Ym":{"k":[],"b":[]},"bKs":{"l":["Ym"]},"c5n":{"au":[]},"d_x":{"au":[]},"dBt":{"bKs":[],"l":["Ym"]},"ckG":{"au":[]},"fNo":{"ec":["eY"],"a_":["eY"],"iM":["eY"],"bk":["eY"],"ec.E":"eY","bk.E":"eY"},"a4m":{"au":[]},"LI":{"Df":[],"HA":[],"lE":[],"pY":[]},"Mo":{"lE":[],"pY":[]}}'))
var y=(function rtii(){var x=B.J
return{D:x("jh"),I:x("eA"),o:x("O9"),U:x("fW<LI>"),h:x("fW<HO>"),C:x("fW<Mo>"),f:x("fW<AQ>"),T:x("BP<lE>"),u:x("m<a_<n>>"),g:x("m<n>"),e:x("m<d9>"),c:x("m<dO>"),H:x("m<eY>"),s:x("m<j>"),F:x("m<b>"),n:x("m<p>"),t:x("m<v>"),p:x("n"),v:x("GI"),A:x("Bo"),_:x("a8B"),X:x("ahQ"),Q:x("OC"),E:x("zj"),P:x("d9"),J:x("dO"),y:x("kd<Fz?>"),G:x("+(ae?,ae?)"),x:x("E"),w:x("nw"),a:x("A7"),j:x("Px"),i:x("p"),S:x("v"),M:x("~()")}})();(function constants(){var x=a.makeConstList
D.a1t=new A.a4m(0,"second")
D.hOI=new B.r(D.a1t,1)
D.hOL=new B.r(D.a1t,5)
D.hOJ=new B.r(D.a1t,15)
D.hOK=new B.r(D.a1t,30)
D.a1u=new A.a4m(1,"minute")
D.hOM=new B.r(D.a1u,1)
D.hOP=new B.r(D.a1u,5)
D.hON=new B.r(D.a1u,15)
D.hOO=new B.r(D.a1u,30)
D.a1v=new A.a4m(2,"hour")
D.hOQ=new B.r(D.a1v,1)
D.hOS=new B.r(D.a1v,3)
D.hOT=new B.r(D.a1v,6)
D.hOR=new B.r(D.a1v,12)
D.aGs=new A.a4m(3,"day")
D.hOU=new B.r(D.aGs,1)
D.hOV=new B.r(D.aGs,2)
D.bHv=new A.a4m(4,"week")
D.hOW=new B.r(D.bHv,1)
D.aiB=new A.a4m(5,"month")
D.hOX=new B.r(D.aiB,1)
D.hOY=new B.r(D.aiB,3)
D.hOZ=new B.r(D.aiB,6)
D.aiC=new A.a4m(6,"year")
D.hP_=new B.r(D.aiC,1)
D.ffc=x([D.hOI,D.hOL,D.hOJ,D.hOK,D.hOM,D.hOP,D.hON,D.hOO,D.hOQ,D.hOS,D.hOT,D.hOR,D.hOU,D.hOV,D.hOW,D.hOX,D.hOY,D.hOZ,D.hP_],B.J("m<+(a4m,v)>"))
D.bcq=x([],y.c)
D.aA6=new E.bfK(3,"hoverOnly")
D.iY=new A.d_x(0,"alongX")
D.k1=new A.d_x(1,"nearest")
D.di=new A.c5n(0,"linear")
D.EE=new A.c5n(1,"time")
D.eP=new A.c5n(2,"band")
D.hQm=new B.r(C.cx,C.da)
D.hQn=new B.r(C.dc,C.cP)
D.hQo=new B.r(C.cP,C.dc)
D.bwX=new B.ia([C.bP],B.J("ia<ty>"))
D.iJy=new B.Z5(0.001,10)
D.bBQ=B.cn("LI")
D.bC3=B.cn("Mo")
D.bFg=new A.ckG(0,"reads")
D.ahr=new A.ckG(1,"moves")
D.bFh=new A.ckG(2,"marks")})();(function lazyInitializers(){var x=a.lazyFinal
x($,"xCG","wes",()=>Q.uRD(0,T.h5))})()};
(a=>{a["IFGIguVJwWXp23QAqVOnkOMRa1A="]=a.current})($__dart_deferred_initializers__);