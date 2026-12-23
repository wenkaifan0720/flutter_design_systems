((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
pwA(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.d1([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
qnY(d,e,f){var x
A:{if(D.cm===d||D.pF===d){x=e-f
break A}if(D.vx===d){x=e-0.5857864376269049*f
break A}if(D.aiK===d||D.aiL===d){x=e
break A}if(D.aiM===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
oLN(d,e){var x,w=B.mO(d,e,0.3333333333333333)
w.toString
x=B.mO(d,e,0.6666666666666666)
x.toString
return new B.d1([d,w,x,e])},
psI(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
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
oKM(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.psI(new A.nsf(),new A.nsg(),2)
case 5:return A.psI(new A.nsh(),new A.nsi(),2)
case 1:return D.eb9
case 2:return B.a([A.oLN(C.k4,C.dg)],y.e)
case 3:return B.a([A.oLN(C.k4,G.zc),A.oLN(G.zc,C.dg)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.h.cG(x)))
v=new A.nsj()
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
quN(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aL(d,y.S)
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
C.d.ky(f,w)
C.d.a6L(f,w,B.a([new B.d1([p,new B.p(r,l),new B.p(i,h),g]),new B.d1([g,new B.p(t,s),new B.p(k,j),m])],x))}return f},
pwX(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.eJ(8,D.f43,!1,y.S)
for(x=y.e,w=J.cF(d),v=0;v<6;++v){u=D.YF[v]
t=w.u(d,u.a)
if(t===0)continue
s=A.quN(A.oKM(u,e,f))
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
nx5(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.YF[x]===d?1:0)
return w},
oLM(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cF(d),w=J.cF(e),v=0;v<x.gaf(d);++v)u.push(x.u(d,v)+(w.u(e,v)-x.u(d,v))*f)
return u},
ah0(d){var x,w,v
for(x=J.cF(d),w=0,v=1;v<x.gaf(d);++v)if(x.u(d,v)>x.u(d,w))w=v
return D.YF[w]},
eTO(d){var x,w,v,u=A.ah0(d).a
for(x=J.cF(d),w=0;w<x.gaf(d);++w){v=x.u(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
ua(d,e,f,g,h){var x=null
return new A.nf(h,x,d,f,e?D.b6T:D.FZ,x,x,x,0,g)},
Yv(d){var x,w,v,u=null
A:{if(d instanceof A.nf){x=d
break A}if(d instanceof B.cq){w=d.a
v=d.b
x=A.ua(v,!1,u,w,D.cm)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.ua(v,!1,u,w,D.pF)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.ua(v,!1,u,w,D.vx)
break A}if(d instanceof B.lR){w=d.a
x=A.ua(C.bx,!0,u,w,D.cm)
break A}x=u
break A}return x},
pcf(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.oLM(d.gaiI(),e.gaiI(),f)
if(d.gazR()||e.gazR()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.oLM(d.aGH(v),e.aGH(v),f))
u=C.d.cN(w,new A.hyI())
t=B.fO(d.a,e.a,f)
s=A.ah0(x)
r=A.ah0(w[0])
q=A.ah0(w[1])
p=A.ah0(w[2])
o=A.ah0(w[3])
n=B.rs(d.d,e.d,f)
n.toString
m=A.pwA(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bt(l,e.e,f)
else l=f<0.5?l:e.e
k=A.eTO(x)
if(u)w=null
j=B.q3(d.x,e.x,f)
i=B.bt(d.y,e.y,f)
i.toString
return new A.nf(s,new A.ddx(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.fO(d.a,e.a,f)
t=A.ah0(x)
s=B.rs(d.d,e.d,f)
s.toString
r=A.pwA(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bt(q,e.e,f)
else q=f<0.5?q:e.e
p=A.eTO(x)
o=B.q3(d.x,e.x,f)
n=B.bt(d.y,e.y,f)
n.toString
return new A.nf(t,null,s,q,r,p,null,o,n,w)},
q1Z(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bA(d[x],e[x]))return!1
return!0},
P1:function P1(d,e){this.a=d
this.b=e},
nsf:function nsf(){},
nsg:function nsg(){},
nsh:function nsh(){},
nsi:function nsi(){},
nsj:function nsj(){},
ddx:function ddx(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hyR:function hyR(){},
nf:function nf(d,e,f,g,h,i,j,k,l,m){var _=this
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
hyN:function hyN(){},
hyI:function hyI(){},
hyM:function hyM(){},
hyJ:function hyJ(d,e){this.a=d
this.b=e},
hyL:function hyL(d,e,f){this.a=d
this.b=e
this.c=f},
hyK:function hyK(d,e){this.a=d
this.b=e},
hyH:function hyH(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
hyO:function hyO(){},
mo:function mo(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
hyP:function hyP(d){this.a=d},
hyQ:function hyQ(){},
ed2:function ed2(){},
ed3:function ed3(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[307],A)
D=c[856]
E=c[581]
G=c[807]
H=c[340]
F=c[403]
A.P1.prototype={
a9(){return"RawCornerStyle."+this.b}}
A.ddx.prototype={
gaCE(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb2(d){return C.d.cN(this.gaCE(),new A.hyR())},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.ddx&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga8(d){var x=this
return B.aM(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
mp(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.v("topStart",t.a),new B.v("topEnd",t.b),new B.v("bottomStart",t.c),new B.v("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.an(s,", ")+")"},
N(d){return this.mp()}}
A.nf.prototype={
gBY(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gaiI(){var x=this.r
return x==null?A.nx5(this.b):x},
gazR(){if(this.w==null){var x=this.c
x=x==null?null:x.gb2(0)
x=x===!1}else x=!0
return x},
aGH(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gaCE()[d]
if(w!=null)return A.nx5(w)
return this.gaiI()},
gag7(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.cm){w=x.c
w=w==null?null:C.d.cN(w.gaCE(),new A.hyN())
w=w!==!1}return w},
aLL(d,e){var x=this,w=x.x
return new A.nf(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.J:w).G(0,d),Math.max(x.y,e),x.a)},
rh(d){return this.aLL(d,0)},
gf1(){var x=this.a.gi8()
return new B.L(x,x,x,x)},
W(d){var x,w=this,v=w.a.W(d),u=w.d.bj(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bj(0,d)
return new A.nf(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
akd(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.FZ
return new A.nf(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
bg(d){var x=null
return this.akd(x,x,x,d,x)},
jI(d){var x=null
return this.akd(d,x,x,x,x)},
aIK(d,e){return this.akd(d,e,null,null,null)},
ke(d,e){var x=A.Yv(d)
if(x!=null)return A.pcf(x,this,e)
return this.uC(d,e)},
ko(d,e){var x=A.Yv(d)
if(x!=null)return A.pcf(this,x,e)
return this.uD(d,e)},
bgU(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.a4(a4),a1=d.x,a2=a1==null?null:a1.a4(a4)
if(a2==null)a2=C.J
x=a3.aB(-a5)
w=new A.hyM()
v=new A.hyK(new A.hyJ(d,w),new A.hyL(d,Math.max(x.gaD()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.B
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gazR()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.aGH(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.eJ(4,d.gaiI(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].ua(0,C.au)
o=g[1].ua(0,C.au)
f=g[2].ua(0,C.au)
e=B.q7(x,g[3].ua(0,C.au),f,a1,o).Gm()
return new B.bH(x,B.a([new B.an(e.e,e.f),new B.an(e.r,e.w),new B.an(e.x,e.y),new B.an(e.z,e.Q)],y.K),m)},
a2s(d,e,f){var x=this.bgU(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.q7(x.a,w[3],t,v,u)},
cBN(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a3.a,d=a3.b,a0=a3.c,a1=a3.d,a2=B.a([new B.p(e,d),new B.p(a0,d),new B.p(a0,a1),new B.p(e,a1)],y.g)
a1=$.C()
e=B.a([],y.v)
x=new B.ac(a1.r,C.O,null,null,e)
for(d=a5==null,w=this.r,a0=w==null,a1=this.b,v=0;v<4;++v){u=(v&1)===1
if(u){t=a4[v]
s=t.a}else{t=a4[v]
s=t.b}r=u?t.b:t.a
q=new A.hyH(a2,v,s,r)
p=q.$1(C.k4)
u=p.a
t=p.b
if(v===0){u=new B.bn(u,t)
e.push(u)
t=x.f
if(t!=null)u.bM(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}else{u=new B.aq(u,t)
e.push(u)
t=x.f
if(t!=null)u.bM(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}if(d)o=a0?A.oKM(a1,s,r):A.pwX(w,s,r)
else{n=a5[v]
o=A.eTO(n)==null?A.oKM(A.ah0(n),s,r):A.pwX(n,s,r)}for(u=o.length,m=0;m<o.length;o.length===u||(0,B.A)(o),++m){t=o[m].a
l=t[1]
k=t[2]
j=t[3]
i=q.$1(l)
h=q.$1(k)
g=q.$1(j)
t=new B.oC(i.a,i.b,h.a,h.b,g.a,g.b)
e.push(t)
f=x.f
if(f!=null)t.bM(f)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.I(new B.de())
return x},
CZ(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.gag7()){x=new B.ac($.C().r,C.O,null,null,B.a([],y.v))
x.I(new B.eE(p.a2s(d,e,f)))
return x}x=$.pKc()
B.mL(p)
w=x.a.get(p)
if(w==null){w=B.av(y.z,y.i)
x.a2(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bH(new B.E(v,t),e,f)
r=w.u(0,s)
if(r==null){if(w.gaf(w)>=8)w.bX(0)
q=p.bgU(new B.x(0,0,0+v,0+t),e,f)
r=p.cBN(q.a,q.b,q.c)
w.a2(0,s,r)}return r.bL(new B.p(x,u))},
cO(d,e){return this.CZ(d,e,0)},
ih(d){return this.cO(d,null)},
hg(d,e){return this.CZ(d,e,this.a.gi8())},
ms(d){return this.hg(d,null)},
gqs(){return!0},
mE(d,e,f,g){if(this.gag7())d.c0(this.a2s(e,g,0),f)
else d.aa(this.CZ(e,g,0),f)},
wm(d,e,f){return this.mE(d,e,f,null)},
fO(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.b7)return
x=t.b
if(x===0){if(u.gag7())d.c0(u.a2s(e,f,0),t.lh())
else d.aa(u.CZ(e,f,0),t.lh())
return}if(u.gag7()){x=u.a2s(e,f,-t.gwG())
w=u.a2s(e,f,t.gi8())
$.C()
v=B.G()
v.r=t.a.gt()
d.ye(x,w,v)
return}d.aa(u.CZ(e,f,-(x*t.d)/2),t.lh())},
K(d,e){return this.fO(d,e,null)},
j(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.nf&&e.a.j(0,x.a)&&e.b===x.b&&J.H(e.c,x.c)&&e.d.j(0,x.d)&&e.f.j(0,x.f)&&e.e==x.e&&B.bA(e.r,x.r)&&A.q1Z(e.w,x.w)&&J.H(e.x,x.x)&&e.y===x.y},
ga8(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.dc(v)
x=w.w
if(x==null)x=null
else x=B.dc(new B.rx(x,new A.hyO(),B.aO(x).m("rx<1,a8?>")))
return B.aM(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gBY())x="full"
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
bpZ(d,e){var x,w,v,u=this,t=null,s=d===E.bp
if(s||d===E.bd)x=C.bx
else{x=u.he(d)
x=B.fF(new B.an(x,x))}w=s?D.b6T:D.FZ
v=s?u.r:t
return new A.nf(u.a,t,x,v,w,u.w,t,t,0,e)},
F7(d){return this.bpZ(d,C.q)},
aHC(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.bd
x=d.b
if(x==null)x=E.bd
w=d.c
if(w==null)w=E.bd
v=d.d
if(v==null)v=E.bd
if(i===x&&x===w&&w===v)return k.bpZ(i,e)
u=new A.hyP(k)
t=new A.hyQ()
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
return new A.nf(k.a,j,new H.iM(r,q,p,u),l,new B.d1([o,n,m,t]),k.w,j,j,0,e)},
qb(d){return this.aHC(d,C.q)},
tT(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.mo(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
Ln(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.mo(v,u,t,s,r,q,x.r,w)},
br8(d){var x=null
return this.Ln(x,d,x,x,x,x)},
brj(d){var x=null
return this.Ln(x,x,x,x,d,x)},
bre(d){var x=null
return this.Ln(x,x,x,d,x,x)},
brc(d){var x=null
return this.Ln(x,x,d,x,x,x)},
br7(d){var x=null
return this.Ln(d,x,x,x,x,x)},
brl(d){var x=null
return this.Ln(x,x,x,x,x,d)},
ake(d,e,f,g,h){return this.Ln(d,e,f,g,h,null)},
a5i(d,e,f,g){return this.Ln(null,d,e,f,g,null)},
j(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.mo&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bA(e.w,w.w)
else x=!0
return x},
ga8(d){var x=this,w=x.w
if(w==null)w=null
else w=B.dc(w)
return B.aM(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.ed2.prototype={}
A.ed3.prototype={}
var z=a.updateTypes(["z(P1?)","an(mP)","q(mP)"])
A.nsf.prototype={
$1(d){return new B.p(1-Math.sin(d),1-Math.cos(d))},
$S:237}
A.nsg.prototype={
$1(d){return new B.p(-Math.cos(d),Math.sin(d))},
$S:237}
A.nsh.prototype={
$1(d){return new B.p(Math.cos(d),Math.sin(d))},
$S:237}
A.nsi.prototype={
$1(d){return new B.p(-Math.sin(d),Math.cos(d))},
$S:237}
A.nsj.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.h.cr(e*d)/e},
$S:14}
A.hyR.prototype={
$1(d){return d==null},
$S:z+0}
A.hyN.prototype={
$1(d){return d==null||d===D.cm},
$S:z+0}
A.hyI.prototype={
$1(d){return A.eTO(d)==null},
$S:1820}
A.hyM.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cF(d),w=0,v=0;v<6;++v){u=D.YF[v]
t=x.u(d,u.a)
if(t!==0)w+=t*A.qnY(u,e,f)}return w},
$S:805}
A.hyJ.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:805}
A.hyL.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eX(this.c.$3(d,x,e)),0))},
$S:1822}
A.hyK.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.an(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.h.E(g,0,1)
if(g===0)return w
x=this.b
x=B.a4N(w,new B.an(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1823}
A.hyH.prototype={
$1(d){var x=this,w=x.b
return x.a[w].av(0,D.ejY[w].bj(0,d.a*x.c)).av(0,D.e4q[w].bj(0,d.b*x.d))},
$S:347}
A.hyO.prototype={
$1(d){return d},
$S:437}
A.hyP.prototype={
$1(d){var x
if(d===E.bd||d===E.bp)x=C.au
else{x=this.a.he(d)
x=new B.an(x,x)}return x},
$S:z+1}
A.hyQ.prototype={
$1(d){return d===E.bp?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.P1,B.fZ)
v(B.d7,[A.nsf,A.nsg,A.nsh,A.nsi,A.hyR,A.hyN,A.hyI,A.hyM,A.hyJ,A.hyK,A.hyH,A.hyO,A.hyP,A.hyQ])
v(B.dX,[A.nsj,A.hyL])
v(B.a8,[A.ed3,A.ed2])
w(A.ddx,A.ed3)
w(A.nf,B.df)
w(A.mo,A.ed2)
x(A.ed2,B.bC)
x(A.ed3,B.bC)})()
B.cw(b.typeUniverse,JSON.parse('{"nf":{"df":[],"f5":[]}}'))
var y=(function rtii(){var x=B.M
return{_:x("qV"),b:x("o<V<q>>"),g:x("o<p>"),v:x("o<eK>"),K:x("o<an>"),U:x("o<mP>"),e:x("o<+(p,p,p,p)>"),s:x("o<m>"),n:x("o<q>"),m:x("o<P1?>"),H:x("V<q>"),i:x("im"),z:x("+(E,nu?,q)"),S:x("+(p,p,p,p)"),Q:x("r4")}})();(function constants(){var x=a.makeConstList
D.vx=new A.P1(2,"bevel")
D.cm=new A.P1(0,"round")
D.FZ=new B.d1([0,0,0,0])
D.e4q=x([C.k4,C.dg,F.K8,F.oq],y.g)
D.pF=new A.P1(1,"continuous")
D.aiK=new A.P1(3,"notch")
D.aiL=new A.P1(4,"step")
D.aiM=new A.P1(5,"concave")
D.YF=x([D.cm,D.pF,D.vx,D.aiK,D.aiL,D.aiM],B.M("o<P1>"))
D.eE9=new B.p(0.72,0)
D.eEI=new B.p(0.44,0)
D.b_t=new B.p(0.22,0.22)
D.f3S=new B.d1([C.k4,D.eE9,D.eEI,D.b_t])
D.eD2=new B.p(0,0.44)
D.eDs=new B.p(0,0.72)
D.f3U=new B.d1([D.b_t,D.eD2,D.eDs,C.dg])
D.eb9=x([D.f3S,D.f3U],y.e)
D.ejY=x([C.dg,F.K8,F.oq,C.k4],y.g)
D.vw=new A.mo(D.cm,4,8,12,16,28,null,null)
D.b6T=new B.d1([1,1,1,1])
D.f43=new B.d1([C.H,C.H,C.H,C.H])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"qSV","pKc",()=>B.qA("RawCornerBorder paths"))})()};
(a=>{a["y+3Oex+3xKtkL4YwZ2j/a+jOrFU="]=a.current})($__dart_deferred_initializers__);