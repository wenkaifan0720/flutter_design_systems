((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
pxk(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.d1([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
qoO(d,e,f){var x
A:{if(D.cm===d||D.os===d){x=e-f
break A}if(D.tX===d){x=e-0.5857864376269049*f
break A}if(D.a2U===d||D.a2V===d){x=e
break A}if(D.aiO===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
oMC(d,e){var x,w=B.mO(d,e,0.3333333333333333)
w.toString
x=B.mO(d,e,0.6666666666666666)
x.toString
return new B.d1([d,w,x,e])},
ptr(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
for(x=0;x<f;){w=x*n
v=d.$1(w)
u=d.$1(w)
w=e.$1(w)
t=w.a
w=w.b
s=u.a
u=u.b;++x
r=x*n
q=d.$1(r)
p=e.$1(r)
o=p.a
p=p.b
l.push(new B.d1([v,new B.p(s+t*m,u+w*m),new B.p(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
puP(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.ptr(new A.nsZ(),new A.nt_(),2)
case 5:return A.ptr(new A.nt0(),new A.nt1(),2)
case 1:return D.ebe
case 2:return B.a([A.oMC(C.k4,C.dg)],y.e)
case 3:return B.a([A.oMC(C.k4,G.ze),A.oMC(G.ze,C.dg)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.h.cG(x)))
v=new A.nt2()
u=B.a([C.k4],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.p(v.$2(1-(t-1)/x,e),r))
u.push(new B.p(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.mO(s,p,0.3333333333333333)
o.toString
n=B.mO(s,p,0.6666666666666666)
n.toString
x.push(new B.d1([s,o,n,p]))}return x}},
qvF(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aL(d,y.S)
for(x=y.e;f.length<8;){for(w=0,v=-1,u=0;u<f.length;++u){t=f[u].a
s=t[3]
t=t[0]
r=s.a-t.a
t=s.b-t.b
q=Math.sqrt(r*r+t*t)
if(q>v+1e-9){v=q
w=u}}t=f[w].a
p=t[0]
o=t[1]
n=t[2]
m=t[3]
t=o.a
s=o.b
r=(p.a+t)/2
l=(p.b+s)/2
k=n.a
j=n.b
t=(t+k)/2
s=(s+j)/2
k=(k+m.a)/2
j=(j+m.b)/2
i=(r+t)/2
h=(l+s)/2
t=(t+k)/2
s=(s+j)/2
g=new B.p((i+t)/2,(h+s)/2)
C.d.kz(f,w)
C.d.a6N(f,w,B.a([new B.d1([p,new B.p(r,l),new B.p(i,h),g]),new B.d1([g,new B.p(t,s),new B.p(k,j),m])],x))}return f},
qtg(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.eI(8,D.f49,!1,y.S)
for(x=y.e,w=J.cF(d),v=0;v<6;++v){u=D.YG[v]
t=w.u(d,u.a)
if(t===0)continue
s=A.qvF(A.puP(u,e,f))
r=B.a([],x)
for(q=0;q<8;++q){p=h[q].a
o=p[0]
n=s[q].a
m=n[0]
l=p[1]
k=n[1]
j=p[2]
i=n[2]
p=p[3]
n=n[3]
r.push(new B.d1([new B.p(o.a+m.a*t,o.b+m.b*t),new B.p(l.a+k.a*t,l.b+k.b*t),new B.p(j.a+i.a*t,j.b+i.b*t),new B.p(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
nxP(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.YG[x]===d?1:0)
return w},
oMB(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cF(d),w=J.cF(e),v=0;v<x.gaf(d);++v)u.push(x.u(d,v)+(w.u(e,v)-x.u(d,v))*f)
return u},
ahf(d){var x,w,v
for(x=J.cF(d),w=0,v=1;v<x.gaf(d);++v)if(x.u(d,v)>x.u(d,w))w=v
return D.YG[w]},
eU6(d){var x,w,v,u=A.ahf(d).a
for(x=J.cF(d),w=0;w<x.gaf(d);++w){v=x.u(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
ub(d,e,f,g,h){var x=null
return new A.n2(h,x,d,f,e?D.b6W:D.G1,x,x,x,0,g)},
YA(d){var x,w,v,u=null
A:{if(d instanceof A.n2){x=d
break A}if(d instanceof B.ck){w=d.a
v=d.b
x=A.ub(v,!1,u,w,D.cm)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.ub(v,!1,u,w,D.os)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.ub(v,!1,u,w,D.tX)
break A}if(d instanceof B.lR){w=d.a
x=A.ub(C.bx,!0,u,w,D.cm)
break A}x=u
break A}return x},
pd3(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.oMB(d.gaiM(),e.gaiM(),f)
if(d.gazZ()||e.gazZ()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.oMB(d.aGP(v),e.aGP(v),f))
u=C.d.cN(w,new A.hz8())
t=B.fO(d.a,e.a,f)
s=A.ahf(x)
r=A.ahf(w[0])
q=A.ahf(w[1])
p=A.ahf(w[2])
o=A.ahf(w[3])
n=B.rs(d.d,e.d,f)
n.toString
m=A.pxk(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bt(l,e.e,f)
else l=f<0.5?l:e.e
k=A.eU6(x)
if(u)w=null
j=B.q3(d.x,e.x,f)
i=B.bt(d.y,e.y,f)
i.toString
return new A.n2(s,new A.ddM(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.fO(d.a,e.a,f)
t=A.ahf(x)
s=B.rs(d.d,e.d,f)
s.toString
r=A.pxk(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bt(q,e.e,f)
else q=f<0.5?q:e.e
p=A.eU6(x)
o=B.q3(d.x,e.x,f)
n=B.bt(d.y,e.y,f)
n.toString
return new A.n2(t,null,s,q,r,p,null,o,n,w)},
q2O(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bA(d[x],e[x]))return!1
return!0},
P7:function P7(d,e){this.a=d
this.b=e},
nsZ:function nsZ(){},
nt_:function nt_(){},
nt0:function nt0(){},
nt1:function nt1(){},
nt2:function nt2(){},
ddM:function ddM(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hzh:function hzh(){},
n2:function n2(d,e,f,g,h,i,j,k,l,m){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.f=h
_.r=i
_.w=j
_.x=k
_.y=l
_.a=m},
hzd:function hzd(){},
hz8:function hz8(){},
hzc:function hzc(){},
hz9:function hz9(d,e){this.a=d
this.b=e},
hzb:function hzb(d,e,f){this.a=d
this.b=e
this.c=f},
hza:function hza(d,e){this.a=d
this.b=e},
hz7:function hz7(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hze:function hze(){},
mo:function mo(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
hzf:function hzf(d){this.a=d},
hzg:function hzg(){},
edj:function edj(){},
edk:function edk(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[309],A)
D=c[858]
E=c[583]
G=c[809]
H=c[341]
F=c[405]
A.P7.prototype={
a9(){return"RawCornerStyle."+this.b}}
A.ddM.prototype={
gaCN(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb2(d){return C.d.cN(this.gaCN(),new A.hzh())},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.ddM&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga8(d){var x=this
return B.aM(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
mp(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.v("topStart",t.a),new B.v("topEnd",t.b),new B.v("bottomStart",t.c),new B.v("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.an(s,", ")+")"},
N(d){return this.mp()}}
A.n2.prototype={
gAO(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gaiM(){var x=this.r
return x==null?A.nxP(this.b):x},
gazZ(){if(this.w==null){var x=this.c
x=x==null?null:x.gb2(0)
x=x===!1}else x=!0
return x},
aGP(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gaCN()[d]
if(w!=null)return A.nxP(w)
return this.gaiM()},
gaga(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.cm){w=x.c
w=w==null?null:C.d.cN(w.gaCN(),new A.hzd())
w=w!==!1}return w},
aLQ(d,e){var x=this,w=x.x
return new A.n2(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.J:w).G(0,d),Math.max(x.y,e),x.a)},
rh(d){return this.aLQ(d,0)},
gf1(){var x=this.a.ghS()
return new B.L(x,x,x,x)},
W(d){var x,w=this,v=w.a.W(d),u=w.d.bj(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bj(0,d)
return new A.n2(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
akg(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.G1
return new A.n2(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
bg(d){var x=null
return this.akg(x,x,x,d,x)},
jI(d){var x=null
return this.akg(d,x,x,x,x)},
aIR(d,e){return this.akg(d,e,null,null,null)},
kf(d,e){var x=A.YA(d)
if(x!=null)return A.pd3(x,this,e)
return this.uC(d,e)},
kp(d,e){var x=A.YA(d)
if(x!=null)return A.pd3(this,x,e)
return this.uD(d,e)},
bh0(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.a4(a4),a1=d.x,a2=a1==null?null:a1.a4(a4)
if(a2==null)a2=C.J
x=a3.aB(-a5)
w=new A.hzc()
v=new A.hza(new A.hz9(d,w),new A.hzb(d,Math.max(x.gaD()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.B
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gazZ()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.aGP(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.eI(4,d.gaiM(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].ud(0,C.au)
o=g[1].ud(0,C.au)
f=g[2].ud(0,C.au)
e=B.q7(x,g[3].ud(0,C.au),f,a1,o).Gn()
return new B.bH(x,B.a([new B.ao(e.e,e.f),new B.ao(e.r,e.w),new B.ao(e.x,e.y),new B.ao(e.z,e.Q)],y.K),m)},
a2u(d,e,f){var x=this.bh0(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.q7(x.a,w[3],t,v,u)},
cC5(a5,a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a5.a,a1=a5.b,a2=a5.c,a3=a5.d,a4=B.a([new B.p(a0,a1),new B.p(a2,a1),new B.p(a2,a3),new B.p(a0,a3)],y.g)
a3=$.C()
a0=B.a([],y.v)
x=new B.ad(a3.r,C.O,d,d,a0)
for(a1=a7==null,a2=!a1,w=this.r,v=this.b,u=0;u<4;++u){a3=(u&1)===1
if(a3){t=a6[u]
s=t.a}else{t=a6[u]
s=t.b}r=a3?t.b:t.a
q=new A.hz7(a4,u,s,r)
p=q.$1(C.k4)
a3=p.a
t=p.b
if(u===0){a3=new B.bn(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bM(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}else{a3=new B.ar(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bM(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}o=a1?d:a7[u]
if(o==null)o=w
if(o==null)n=v
else n=a2&&A.eU6(o)==null?A.ahf(o):d
if(n==null){o.toString
m=A.qtg(o,s,r)}else m=A.puP(n,s,r)
l=n===D.tX||n===D.a2U||n===D.a2V
for(a3=m.length,k=0;k<m.length;m.length===a3||(0,B.A)(m),++k){t=m[k].a
j=t[1]
i=t[2]
h=q.$1(t[3])
if(l){t=new B.ar(h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bM(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null
continue}f=q.$1(j)
e=q.$1(i)
t=new B.oD(f.a,f.b,e.a,e.b,h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bM(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.J(new B.de())
return x},
D_(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.gaga()){x=new B.ad($.C().r,C.O,null,null,B.a([],y.v))
x.J(new B.fe(p.a2u(d,e,f)))
return x}x=$.pL0()
B.mA(p)
w=x.a.get(p)
if(w==null){w=B.av(y.z,y.i)
x.a2(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bH(new B.E(v,t),e,f)
r=w.u(0,s)
if(r==null){if(w.gaf(w)>=8)w.bX(0)
q=p.bh0(new B.x(0,0,0+v,0+t),e,f)
r=p.cC5(q.a,q.b,q.c)
w.a2(0,s,r)}return r.bL(new B.p(x,u))},
cO(d,e){return this.D_(d,e,0)},
iw(d){return this.cO(d,null)},
hu(d,e){return this.D_(d,e,this.a.ghS())},
mt(d){return this.hu(d,null)},
gqu(){return!0},
mF(d,e,f,g){if(this.gaga())d.bY(this.a2u(e,g,0),f)
else d.ab(this.D_(e,g,0),f)},
wn(d,e,f){return this.mF(d,e,f,null)},
fP(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.b7)return
x=t.b
if(x===0){if(u.gaga())d.bY(u.a2u(e,f,0),t.li())
else d.ab(u.D_(e,f,0),t.li())
return}if(u.gaga()){x=u.a2u(e,f,-t.gwH())
w=u.a2u(e,f,t.ghS())
$.C()
v=B.G()
v.r=t.a.gt()
d.vz(x,w,v)
return}d.ab(u.D_(e,f,-(x*t.d)/2),t.li())},
K(d,e){return this.fP(d,e,null)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.n2&&e.a.j(0,x.a)&&e.b===x.b&&J.I(e.c,x.c)&&e.d.j(0,x.d)&&e.f.j(0,x.f)&&e.e==x.e&&B.bA(e.r,x.r)&&A.q2O(e.w,x.w)&&J.I(e.x,x.x)&&e.y===x.y},
ga8(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.dc(v)
x=w.w
if(x==null)x=null
else x=B.dc(new B.rw(x,new A.hze(),B.aO(x).m("rw<1,a8?>")))
return B.aM(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gAO())x="full"
else{w=u.d
x=t.length===0?w.N(0):w.N(0)+", full at "+C.d.an(t,", ")}t=u.c
v=t==null||t.gb2(0)?"":" "+t.mp()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.N(0)+")"}}
A.mo.prototype={
he(d){var x,w=this
switch(d.a){case 0:x=0
break
case 1:x=w.b
break
case 2:x=w.c
break
case 3:x=w.d
break
case 4:x=w.e
break
case 5:x=w.f
break
case 6:x=1/0
break
default:x=null}return x},
bq7(d,e){var x,w,v,u=this,t=null,s=d===E.bp
if(s||d===E.bd)x=C.bx
else{x=u.he(d)
x=B.fF(new B.ao(x,x))}w=s?D.b6W:D.G1
v=s?u.r:t
return new A.n2(u.a,t,x,v,w,u.w,t,t,0,e)},
F8(d){return this.bq7(d,C.q)},
aHK(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.bd
x=d.b
if(x==null)x=E.bd
w=d.c
if(w==null)w=E.bd
v=d.d
if(v==null)v=E.bd
if(i===x&&x===w&&w===v)return k.bq7(i,e)
u=new A.hzf(k)
t=new A.hzg()
s=C.d.k(B.a([i,x,w,v],y.U),E.bp)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.n2(k.a,j,new H.iM(r,q,p,u),l,new B.d1([o,n,m,t]),k.w,j,j,0,e)},
qb(d){return this.aHK(d,C.q)},
tV(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.mo(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
Ln(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.mo(v,u,t,s,r,q,x.r,w)},
bri(d){var x=null
return this.Ln(x,d,x,x,x,x)},
brt(d){var x=null
return this.Ln(x,x,x,x,d,x)},
bro(d){var x=null
return this.Ln(x,x,x,d,x,x)},
brm(d){var x=null
return this.Ln(x,x,d,x,x,x)},
brh(d){var x=null
return this.Ln(d,x,x,x,x,x)},
brv(d){var x=null
return this.Ln(x,x,x,x,x,d)},
akh(d,e,f,g,h){return this.Ln(d,e,f,g,h,null)},
a5k(d,e,f,g){return this.Ln(null,d,e,f,g,null)},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.mo&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bA(e.w,w.w)
else x=!0
return x},
ga8(d){var x=this,w=x.w
if(w==null)w=null
else w=B.dc(w)
return B.aM(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.edj.prototype={}
A.edk.prototype={}
var z=a.updateTypes(["z(P7?)","ao(mP)","q(mP)"])
A.nsZ.prototype={
$1(d){return new B.p(1-Math.sin(d),1-Math.cos(d))},
$S:224}
A.nt_.prototype={
$1(d){return new B.p(-Math.cos(d),Math.sin(d))},
$S:224}
A.nt0.prototype={
$1(d){return new B.p(Math.cos(d),Math.sin(d))},
$S:224}
A.nt1.prototype={
$1(d){return new B.p(-Math.sin(d),Math.cos(d))},
$S:224}
A.nt2.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.h.cr(e*d)/e},
$S:14}
A.hzh.prototype={
$1(d){return d==null},
$S:z+0}
A.hzd.prototype={
$1(d){return d==null||d===D.cm},
$S:z+0}
A.hz8.prototype={
$1(d){return A.eU6(d)==null},
$S:1826}
A.hzc.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cF(d),w=0,v=0;v<6;++v){u=D.YG[v]
t=x.u(d,u.a)
if(t!==0)w+=t*A.qoO(u,e,f)}return w},
$S:807}
A.hz9.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:807}
A.hzb.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eW(this.c.$3(d,x,e)),0))},
$S:1828}
A.hza.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.ao(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.h.E(g,0,1)
if(g===0)return w
x=this.b
x=B.a4U(w,new B.ao(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1829}
A.hz7.prototype={
$1(d){var x=this,w=x.b
return x.a[w].av(0,D.ek2[w].bj(0,d.a*x.c)).av(0,D.e4v[w].bj(0,d.b*x.d))},
$S:354}
A.hze.prototype={
$1(d){return d},
$S:497}
A.hzf.prototype={
$1(d){var x
if(d===E.bd||d===E.bp)x=C.au
else{x=this.a.he(d)
x=new B.ao(x,x)}return x},
$S:z+1}
A.hzg.prototype={
$1(d){return d===E.bp?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.P7,B.fW)
v(B.d6,[A.nsZ,A.nt_,A.nt0,A.nt1,A.hzh,A.hzd,A.hz8,A.hzc,A.hz9,A.hza,A.hz7,A.hze,A.hzf,A.hzg])
v(B.dU,[A.nt2,A.hzb])
v(B.a8,[A.edk,A.edj])
w(A.ddM,A.edk)
w(A.n2,B.df)
w(A.mo,A.edj)
x(A.edj,B.bC)
x(A.edk,B.bC)})()
B.cv(b.typeUniverse,JSON.parse('{"n2":{"df":[],"f4":[]}}'))
var y=(function rtii(){var x=B.M
return{_:x("qW"),b:x("o<V<q>>"),g:x("o<p>"),v:x("o<eJ>"),K:x("o<ao>"),U:x("o<mP>"),e:x("o<+(p,p,p,p)>"),s:x("o<m>"),n:x("o<q>"),m:x("o<P7?>"),H:x("V<q>"),i:x("it"),z:x("+(E,nv?,q)"),S:x("+(p,p,p,p)"),Q:x("qP")}})();(function constants(){var x=a.makeConstList
D.tX=new A.P7(2,"bevel")
D.cm=new A.P7(0,"round")
D.G1=new B.d1([0,0,0,0])
D.e4v=x([C.k4,C.dg,F.Kb,F.oq],y.g)
D.os=new A.P7(1,"continuous")
D.a2U=new A.P7(3,"notch")
D.a2V=new A.P7(4,"step")
D.aiO=new A.P7(5,"concave")
D.YG=x([D.cm,D.os,D.tX,D.a2U,D.a2V,D.aiO],B.M("o<P7>"))
D.eEf=new B.p(0.72,0)
D.eEO=new B.p(0.44,0)
D.b_w=new B.p(0.22,0.22)
D.f3Y=new B.d1([C.k4,D.eEf,D.eEO,D.b_w])
D.eD8=new B.p(0,0.44)
D.eDy=new B.p(0,0.72)
D.f4_=new B.d1([D.b_w,D.eD8,D.eDy,C.dg])
D.ebe=x([D.f3Y,D.f4_],y.e)
D.ek2=x([C.dg,F.Kb,F.oq,C.k4],y.g)
D.vy=new A.mo(D.cm,4,8,12,16,28,null,null)
D.b6W=new B.d1([1,1,1,1])
D.f49=new B.d1([C.H,C.H,C.H,C.H])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"qTN","pL0",()=>B.qi("RawCornerBorder paths"))})()};
(a=>{a["5therpz6YQzYT92G8yBJGZqd8OY="]=a.current})($__dart_deferred_initializers__);