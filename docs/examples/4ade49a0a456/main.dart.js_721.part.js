((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,F,E,A={
w3p(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.a4([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
x35(d,e,f){var x
A:{if(D.cF===d||D.tK===d){x=e-f
break A}if(D.xG===d){x=e-0.5857864376269049*f
break A}if(D.aij===d||D.aik===d){x=e
break A}if(D.aEb===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
vaZ(d,e){var x,w=B.oL(d,e,0.3333333333333333)
w.toString
x=B.oL(d,e,0.6666666666666666)
x.toString
return new B.a4([d,w,x,e])},
vZ9(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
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
l.push(new B.a4([v,new B.p(s+t*m,u+w*m),new B.p(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
w_V(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.vZ9(new A.te2(),new A.te3(),2)
case 5:return A.vZ9(new A.te4(),new A.te5(),2)
case 1:return D.fBO
case 2:return B.a([A.vaZ(C.lF,C.eS)],y.e)
case 3:return B.a([A.vaZ(C.lF,F.rY),A.vaZ(F.rY,C.eS)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.ce(x)))
v=new A.te6()
u=B.a([C.lF],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.p(v.$2(1-(t-1)/x,e),r))
u.push(new B.p(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.oL(s,p,0.3333333333333333)
o.toString
n=B.oL(s,p,0.6666666666666666)
n.toString
x.push(new B.a4([s,o,n,p]))}return x}},
xbr(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.ao(d,y.S)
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
C.d.lv(f,w)
C.d.a62(f,w,B.a([new B.a4([p,new B.p(r,l),new B.p(i,h),g]),new B.a4([g,new B.p(t,s),new B.p(k,j),m])],x))}return f},
x7Z(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.fc(8,D.hYJ,!1,y.S)
for(x=y.e,w=J.cG(d),v=0;v<6;++v){u=D.acr[v]
t=w.t(d,u.a)
if(t===0)continue
s=A.xbr(A.w_V(u,e,f))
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
r.push(new B.a4([new B.p(o.a+m.a*t,o.b+m.b*t),new B.p(l.a+k.a*t,l.b+k.b*t),new B.p(j.a+i.a*t,j.b+i.b*t),new B.p(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
tk0(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.acr[x]===d?1:0)
return w},
vaW(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cG(d),w=J.cG(e),v=0;v<x.gah(d);++v)u.push(x.t(d,v)+(w.t(e,v)-x.t(d,v))*f)
return u},
awk(d){var x,w,v
for(x=J.cG(d),w=0,v=1;v<x.gah(d);++v)if(x.t(d,v)>x.t(d,w))w=v
return D.acr[w]},
iiI(d){var x,w,v,u=A.awk(d).a
for(x=J.cG(d),w=0;w<x.gah(d);++w){v=x.t(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
zb(d,e,f,g,h){var x=null
return new A.pS(h,x,d,f,e?D.bCK:D.Ol,x,x,x,0,g)},
WP(d){var x,w,v,u=null
A:{if(d instanceof A.pS){x=d
break A}if(d instanceof B.d7){w=d.a
v=d.b
x=A.zb(v,!1,u,w,D.cF)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.zb(v,!1,u,w,D.tK)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.zb(v,!1,u,w,D.xG)
break A}if(d instanceof B.nm){w=d.a
x=A.zb(C.bM,!0,u,w,D.cF)
break A}x=u
break A}return x},
vL5(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.vaW(d.gayX(),e.gayX(),f)
if(d.gaST()||e.gaST()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.vaW(d.b0s(v),e.b0s(v),f))
u=C.d.d0(w,new A.kBp())
t=B.hJ(d.a,e.a,f)
s=A.awk(x)
r=A.awk(w[0])
q=A.awk(w[1])
p=A.awk(w[2])
o=A.awk(w[3])
n=B.xj(d.d,e.d,f)
n.toString
m=A.w3p(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bJ(l,e.e,f)
else l=f<0.5?l:e.e
k=A.iiI(x)
if(u)w=null
j=B.va(d.x,e.x,f)
i=B.bJ(d.y,e.y,f)
i.toString
return new A.pS(s,new A.eLq(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.hJ(d.a,e.a,f)
t=A.awk(x)
s=B.xj(d.d,e.d,f)
s.toString
r=A.w3p(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bJ(q,e.e,f)
else q=f<0.5?q:e.e
p=A.iiI(x)
o=B.va(d.x,e.x,f)
n=B.bJ(d.y,e.y,f)
n.toString
return new A.pS(t,null,s,q,r,p,null,o,n,w)},
wM6(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.br(d[x],e[x]))return!1
return!0},
Tq:function Tq(d,e){this.a=d
this.b=e},
te2:function te2(){},
te3:function te3(){},
te4:function te4(){},
te5:function te5(){},
te6:function te6(){},
eLq:function eLq(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
kBy:function kBy(){},
pS:function pS(d,e,f,g,h,i,j,k,l,m){var _=this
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
kBu:function kBu(){},
kBp:function kBp(){},
kBt:function kBt(){},
kBq:function kBq(d,e){this.a=d
this.b=e},
kBs:function kBs(d,e,f){this.a=d
this.b=e
this.c=f},
kBr:function kBr(d,e){this.a=d
this.b=e},
kBo:function kBo(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
kBv:function kBv(){},
hja:function hja(){}},D
J=c[1]
B=c[0]
C=c[2]
F=c[1128]
E=c[475]
A=a.updateHolder(c[343],A)
D=c[1192]
A.Tq.prototype={
aa(){return"RawCornerStyle."+this.b}}
A.eLq.prototype={
gaW4(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gb8(d){return C.d.d0(this.gaW4(),new A.kBy())},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.eLq&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
gae(d){var x=this
return B.aU(x.a,x.b,x.c,x.d,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b)},
pw(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.r("topStart",t.a),new B.r("topEnd",t.b),new B.r("bottomStart",t.c),new B.r("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.af(s,", ")+")"},
Y(d){return this.pw()}}
A.pS.prototype={
gDA(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gayX(){var x=this.r
return x==null?A.tk0(this.b):x},
gaST(){if(this.w==null){var x=this.c
x=x==null?null:x.gb8(0)
x=x===!1}else x=!0
return x},
b0s(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gaW4()[d]
if(w!=null)return A.tk0(w)
return this.gayX()},
gavy(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.cF){w=x.c
w=w==null?null:C.d.d0(w.gaW4(),new A.kBu())
w=w!==!1}return w},
b6L(d,e){var x=this,w=x.x
return new A.pS(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.A:w).G(0,d),Math.max(x.y,e),x.a)},
ww(d){return this.b6L(d,0)},
gfY(){var x=this.a.gj6()
return new B.E(x,x,x,x)},
R(d){var x,w=this,v=w.a.R(d),u=w.d.bb(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bb(0,d)
return new A.pS(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
aAD(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.Ol
return new A.pS(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
bF(d){var x=null
return this.aAD(x,x,x,d,x)},
lM(d){var x=null
return this.aAD(d,x,x,x,x)},
b3s(d,e){return this.aAD(d,e,null,null,null)},
ll(d,e){var x=A.WP(d)
if(x!=null)return A.vL5(x,this,e)
return this.xs(d,e)},
lu(d,e){var x=A.WP(d)
if(x!=null)return A.vL5(this,x,e)
return this.xt(d,e)},
bMV(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.a7(a4),a1=d.x,a2=a1==null?null:a1.a7(a4)
if(a2==null)a2=C.A
x=a3.ao(-a5)
w=new A.kBt()
v=new A.kBr(new A.kBq(d,w),new A.kBs(d,Math.max(x.gaL()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.I
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gaST()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.b0s(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.fc(4,d.gayX(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].yP(0,C.ax)
o=g[1].yP(0,C.ax)
f=g[2].yP(0,C.ax)
e=B.qy(x,g[3].yP(0,C.ax),f,a1,o).xk()
return new B.be(x,B.a([new B.ap(e.e,e.f),new B.ap(e.r,e.w),new B.ap(e.x,e.y),new B.ap(e.z,e.Q)],y.K),m)},
ae_(d,e,f){var x=this.bMV(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.qy(x.a,w[3],t,v,u)},
dwH(a5,a6,a7){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=null,a0=a5.a,a1=a5.b,a2=a5.c,a3=a5.d,a4=B.a([new B.p(a0,a1),new B.p(a2,a1),new B.p(a2,a3),new B.p(a0,a3)],y.g)
a3=$.A()
a0=B.a([],y.v)
x=new B.af(a3.r,C.S,d,d,a0)
for(a1=a7==null,a2=!a1,w=this.r,v=this.b,u=0;u<4;++u){a3=(u&1)===1
if(a3){t=a6[u]
s=t.a}else{t=a6[u]
s=t.b}r=a3?t.b:t.a
q=new A.kBo(a4,u,s,r)
p=q.$1(C.lF)
a3=p.a
t=p.b
if(u===0){a3=new B.ba(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bN(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}else{a3=new B.ai(a3,t)
a0.push(a3)
t=x.f
if(t!=null)a3.bN(t)
a3=x.e
if(a3!=null)a3.a.delete()
x.e=null}o=a1?d:a7[u]
if(o==null)o=w
if(o==null)n=v
else n=a2&&A.iiI(o)==null?A.awk(o):d
if(n==null){o.toString
m=A.x7Z(o,s,r)}else m=A.w_V(n,s,r)
l=n===D.xG||n===D.aij||n===D.aik
for(a3=m.length,k=0;k<m.length;m.length===a3||(0,B.w)(m),++k){t=m[k].a
j=t[1]
i=t[2]
h=q.$1(t[3])
if(l){t=new B.ai(h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bN(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null
continue}f=q.$1(j)
e=q.$1(i)
t=new B.l3(f.a,f.b,e.a,e.b,h.a,h.b)
a0.push(t)
g=x.f
if(g!=null)t.bN(g)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.L(new B.dt())
return x},
Ea(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.gavy()){x=new B.af($.A().r,C.S,null,null,B.a([],y.v))
x.L(new B.fb(p.ae_(d,e,f)))
return x}x=$.wod()
B.ki(p)
w=x.a.get(p)
if(w==null){w=B.ak(y.z,y.i)
x.a_(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.be(new B.F(v,t),e,f)
r=w.t(0,s)
if(r==null){if(w.gah(w)>=8)w.bV(0)
q=p.bMV(new B.y(0,0,0+v,0+t),e,f)
r=p.dwH(q.a,q.b,q.c)
w.a_(0,s,r)}return r.bW(new B.p(x,u))},
dj(d,e){return this.Ea(d,e,0)},
jx(d){return this.dj(d,null)},
iK(d,e){return this.Ea(d,e,this.a.gj6())},
oU(d){return this.iK(d,null)},
guS(){return!0},
oL(d,e,f,g){if(this.gavy())d.bM(this.ae_(e,g,0),f)
else d.ad(this.Ea(e,g,0),f)},
Ao(d,e,f){return this.oL(d,e,f,null)},
hv(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.bE)return
x=t.b
if(x===0){if(u.gavy())d.bM(u.ae_(e,f,0),t.n6())
else d.ad(u.Ea(e,f,0),t.n6())
return}if(u.gavy()){x=u.ae_(e,f,-t.gBC())
w=u.ae_(e,f,t.gj6())
$.A()
v=B.D()
v.r=t.a.gq()
d.wZ(x,w,v)
return}d.ad(u.Ea(e,f,-(x*t.d)/2),t.n6())},
J(d,e){return this.hv(d,e,null)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.pS&&e.a.i(0,x.a)&&e.b===x.b&&J.J(e.c,x.c)&&e.d.i(0,x.d)&&e.f.i(0,x.f)&&e.e==x.e&&B.br(e.r,x.r)&&A.wM6(e.w,x.w)&&J.J(e.x,x.x)&&e.y===x.y},
gae(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.dw(v)
x=w.w
if(x==null)x=null
else x=B.dw(new B.qt(x,new A.kBv(),B.aH(x).m("qt<1,ah?>")))
return B.aU(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b,C.b)},
Y(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gDA())x="full"
else{w=u.d
x=t.length===0?w.Y(0):w.Y(0)+", full at "+C.d.af(t,", ")}t=u.c
v=t==null||t.gb8(0)?"":" "+t.pw()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.Y(0)+")"}}
A.hja.prototype={}
var z=a.updateTypes(["z(Tq?)"])
A.te2.prototype={
$1(d){return new B.p(1-Math.sin(d),1-Math.cos(d))},
$S:167}
A.te3.prototype={
$1(d){return new B.p(-Math.cos(d),Math.sin(d))},
$S:167}
A.te4.prototype={
$1(d){return new B.p(Math.cos(d),Math.sin(d))},
$S:167}
A.te5.prototype={
$1(d){return new B.p(-Math.sin(d),Math.cos(d))},
$S:167}
A.te6.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cP(e*d)/e},
$S:12}
A.kBy.prototype={
$1(d){return d==null},
$S:z+0}
A.kBu.prototype={
$1(d){return d==null||d===D.cF},
$S:z+0}
A.kBp.prototype={
$1(d){return A.iiI(d)==null},
$S:2091}
A.kBt.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cG(d),w=0,v=0;v<6;++v){u=D.acr[v]
t=x.t(d,u.a)
if(t!==0)w+=t*A.x35(u,e,f)}return w},
$S:921}
A.kBq.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:921}
A.kBs.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.fy(this.c.$3(d,x,e)),0))},
$S:2093}
A.kBr.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.ap(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.i.E(g,0,1)
if(g===0)return w
x=this.b
x=B.afg(w,new B.ap(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:2094}
A.kBo.prototype={
$1(d){var x=this,w=x.b
return x.a[w].aE(0,D.fOY[w].bb(0,d.a*x.c)).aE(0,D.frx[w].bb(0,d.b*x.d))},
$S:369}
A.kBv.prototype={
$1(d){return d},
$S:553};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.Tq,B.fB)
v(B.ds,[A.te2,A.te3,A.te4,A.te5,A.kBy,A.kBu,A.kBp,A.kBt,A.kBq,A.kBr,A.kBo,A.kBv])
v(B.ep,[A.te6,A.kBs])
w(A.hja,B.ah)
w(A.eLq,A.hja)
w(A.pS,B.dZ)
x(A.hja,B.bT)})()
B.cL(b.typeUniverse,JSON.parse('{"Tq":{"aq":[]},"pS":{"dZ":[],"hl":[]}}'))
var y=(function rtii(){var x=B.O
return{_:x("xi"),b:x("n<a0<o>>"),g:x("n<p>"),v:x("n<f2>"),K:x("n<ap>"),e:x("n<+(p,p,p,p)>"),s:x("n<l>"),n:x("n<o>"),m:x("n<Tq?>"),H:x("a0<o>"),i:x("jr"),z:x("+(F,px?,o)"),S:x("+(p,p,p,p)"),Q:x("vp")}})();(function constants(){var x=a.makeConstList
D.xG=new A.Tq(2,"bevel")
D.cF=new A.Tq(0,"round")
D.Ol=new B.a4([0,0,0,0])
D.frx=x([C.lF,C.eS,E.TW,E.rX],y.g)
D.tK=new A.Tq(1,"continuous")
D.aij=new A.Tq(3,"notch")
D.aik=new A.Tq(4,"step")
D.aEb=new A.Tq(5,"concave")
D.acr=x([D.cF,D.tK,D.xG,D.aij,D.aik,D.aEb],B.O("n<Tq>"))
D.heW=new B.p(0.72,0)
D.hfM=new B.p(0.44,0)
D.btZ=new B.p(0.22,0.22)
D.hY6=new B.a4([C.lF,D.heW,D.hfM,D.btZ])
D.hd8=new B.p(0,0.44)
D.hdI=new B.p(0,0.72)
D.hY9=new B.a4([D.btZ,D.hd8,D.hdI,C.eS])
D.fBO=x([D.hY6,D.hY9],y.e)
D.fOY=x([C.eS,E.TW,E.rX,C.lF],y.g)
D.bCK=new B.a4([1,1,1,1])
D.hYJ=new B.a4([C.P,C.P,C.P,C.P])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"xHO","wod",()=>B.ov("RawCornerBorder paths"))})()};
(a=>{a["DJWj6xyaxBY6z4IOcv3A2vJJbqA="]=a.current})($__dart_deferred_initializers__);