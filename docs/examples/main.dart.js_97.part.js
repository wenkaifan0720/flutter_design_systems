((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,H,G,I,F,E,A={
kyd(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.dy([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
lbu(d,e,f){var x
A:{if(D.bB===d||D.lV===d){x=e-f
break A}if(D.pN===d){x=e-0.5857864376269049*f
break A}if(D.a3X===d||D.a3Y===d){x=e
break A}if(D.a3Z===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
k6Y(d,e){var x,w=B.m1(d,e,0.3333333333333333)
w.toString
x=B.m1(d,e,0.6666666666666666)
x.toString
return new B.dy([d,w,x,e])},
kvL(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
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
l.push(new B.dy([v,new B.r(s+t*m,u+w*m),new B.r(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
k6o(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.kvL(new A.jeh(),new A.jei(),2)
case 5:return A.kvL(new A.jej(),new A.jek(),2)
case 1:return D.dm7
case 2:return B.a([A.k6Y(C.jR,C.df)],y.e)
case 3:return B.a([A.k6Y(C.jR,G.vV),A.k6Y(G.vV,C.df)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.d_(x)))
v=new A.jel()
u=B.a([C.jR],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.r(v.$2(1-(t-1)/x,e),r))
u.push(new B.r(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.m1(s,p,0.3333333333333333)
o.toString
n=B.m1(s,p,0.6666666666666666)
n.toString
x.push(new B.dy([s,o,n,p]))}return x}},
lgQ(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aO(d,y.S)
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
g=new B.r((i+t)/2,(h+s)/2)
C.d.ln(f,w)
C.d.Xw(f,w,B.a([new B.dy([p,new B.r(r,l),new B.r(i,h),g]),new B.dy([g,new B.r(t,s),new B.r(k,j),m])],x))}return f},
kyv(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.ed(8,D.dXE,!1,y.S)
for(x=y.e,w=J.cx(d),v=0;v<6;++v){u=D.Nx[v]
t=w.t(d,u.a)
if(t===0)continue
s=A.lgQ(A.k6o(u,e,f))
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
r.push(new B.dy([new B.r(o.a+m.a*t,o.b+m.b*t),new B.r(l.a+k.a*t,l.b+k.b*t),new B.r(j.a+i.a*t,j.b+i.b*t),new B.r(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
jhi(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.Nx[x]===d?1:0)
return w},
k6X(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cx(d),w=J.cx(e),v=0;v<x.gag(d);++v)u.push(x.t(d,v)+(w.t(e,v)-x.t(d,v))*f)
return u},
a_k(d){var x,w,v
for(x=J.cx(d),w=0,v=1;v<x.gag(d);++v)if(x.t(d,v)>x.t(d,w))w=v
return D.Nx[w]},
dpk(d){var x,w,v,u=A.a_k(d).a
for(x=J.cx(d),w=0;w<x.gag(d);++w){v=x.t(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
oV(d,e,f,g,h){var x=null
return new A.jV(h,x,d,f,e?D.aLb:D.yy,x,x,x,0,g)},
Il(d){var x,w,v,u=null
A:{if(d instanceof A.jV){x=d
break A}if(d instanceof B.c8){w=d.a
v=d.b
x=A.oV(v,!1,u,w,D.bB)
break A}if(d instanceof I.nQ){w=d.a
v=d.b
x=A.oV(v,!1,u,w,D.lV)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.oV(v,!1,u,w,D.pN)
break A}if(d instanceof B.j9){w=d.a
x=A.oV(C.bo,!0,u,w,D.bB)
break A}x=u
break A}return x},
knC(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.k6X(d.ga5L(),e.ga5L(),f)
if(d.gak1()||e.gak1()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.k6X(d.apd(v),e.apd(v),f))
u=C.d.cL(w,new A.evu())
t=B.ep(d.a,e.a,f)
s=A.a_k(x)
r=A.a_k(w[0])
q=A.a_k(w[1])
p=A.a_k(w[2])
o=A.a_k(w[3])
n=B.o_(d.d,e.d,f)
n.toString
m=A.kyd(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.b5(l,e.e,f)
else l=f<0.5?l:e.e
k=A.dpk(x)
if(u)w=null
j=B.mt(d.x,e.x,f)
i=B.b5(d.y,e.y,f)
i.toString
return new A.jV(s,new A.cbS(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.ep(d.a,e.a,f)
t=A.a_k(x)
s=B.o_(d.d,e.d,f)
s.toString
r=A.kyd(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.b5(q,e.e,f)
else q=f<0.5?q:e.e
p=A.dpk(x)
o=B.mt(d.x,e.x,f)
n=B.b5(d.y,e.y,f)
n.toString
return new A.jV(t,null,s,q,r,p,null,o,n,w)},
kXZ(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bM(d[x],e[x]))return!1
return!0},
FD:function FD(d,e){this.a=d
this.b=e},
jeh:function jeh(){},
jei:function jei(){},
jej:function jej(){},
jek:function jek(){},
jel:function jel(){},
cbS:function cbS(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
evD:function evD(){},
jV:function jV(d,e,f,g,h,i,j,k,l,m){var _=this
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
evz:function evz(){},
evu:function evu(){},
evy:function evy(){},
evv:function evv(d,e){this.a=d
this.b=e},
evx:function evx(d,e,f){this.a=d
this.b=e
this.c=f},
evw:function evw(d,e){this.a=d
this.b=e},
evt:function evt(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
evA:function evA(){},
j8:function j8(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
evB:function evB(d){this.a=d},
evC:function evC(){},
cWB:function cWB(){},
cWC:function cWC(){}},D
J=c[1]
B=c[0]
C=c[2]
H=c[315]
G=c[769]
I=c[313]
F=c[327]
E=c[322]
A=a.updateHolder(c[290],A)
D=c[588]
A.FD.prototype={
a6(){return"RawCornerStyle."+this.b}}
A.cbS.prototype={
gamh(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gaZ(d){return C.d.cL(this.gamh(),new A.evD())},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.cbS&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga1(d){var x=this
return B.aD(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
kx(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.B("topStart",t.a),new B.B("topEnd",t.b),new B.B("bottomStart",t.c),new B.B("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.aT(s,", ")+")"},
G(d){return this.kx()}}
A.jV.prototype={
gxn(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
ga5L(){var x=this.r
return x==null?A.jhi(this.b):x},
gak1(){if(this.w==null){var x=this.c
x=x==null?null:x.gaZ(0)
x=x===!1}else x=!0
return x},
apd(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gamh()[d]
if(w!=null)return A.jhi(w)
return this.ga5L()},
ga3M(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.bB){w=x.c
w=w==null?null:C.d.cL(w.gamh(),new A.evz())
w=w!==!1}return w},
atx(d,e){var x=this,w=x.x
return new A.jV(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.E:w).C(0,d),Math.max(x.y,e),x.a)},
p0(d){return this.atx(d,0)},
geq(){var x=this.a.gh0()
return new B.L(x,x,x,x)},
aa(d){var x,w=this,v=w.a.aa(d),u=w.d.ba(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.ba(0,d)
return new A.jV(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
a79(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.yy
return new A.jV(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
aQ(d){var x=null
return this.a79(x,x,x,d,x)},
ik(d){var x=null
return this.a79(d,x,x,x,x)},
ar6(d,e){return this.a79(d,e,null,null,null)},
iN(d,e){var x=A.Il(d)
if(x!=null)return A.knC(x,this,e)
return this.pN(d,e)},
iU(d,e){var x=A.Il(d)
if(x!=null)return A.knC(this,x,e)
return this.pO(d,e)},
aRV(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.X(a4),a1=d.x,a2=a1==null?null:a1.X(a4)
if(a2==null)a2=C.E
x=a3.aY(-a5)
w=new A.evy()
v=new A.evw(new A.evv(d,w),new A.evx(d,Math.max(x.gby()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.J
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gak1()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.apd(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.ed(4,d.ga5L(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].pr(0,C.ai)
o=g[1].pr(0,C.ai)
f=g[2].pr(0,C.ai)
e=B.pZ(x,g[3].pr(0,C.ai),f,a1,o).DC()
return new B.bs(x,B.a([new B.ax(e.e,e.f),new B.ax(e.r,e.w),new B.ax(e.x,e.y),new B.ax(e.z,e.Q)],y.K),m)},
U6(d,e,f){var x=this.aRV(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.pZ(x.a,w[3],t,v,u)},
bW5(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a3.a,d=a3.b,a0=a3.c,a1=a3.d,a2=B.a([new B.r(e,d),new B.r(a0,d),new B.r(a0,a1),new B.r(e,a1)],y.g)
a1=$.I()
e=B.a([],y.v)
x=new B.aq(a1.r,C.T,null,null,e)
for(d=a5==null,w=this.r,a0=w==null,a1=this.b,v=0;v<4;++v){u=(v&1)===1
if(u){t=a4[v]
s=t.a}else{t=a4[v]
s=t.b}r=u?t.b:t.a
q=new A.evt(a2,v,s,r)
p=q.$1(C.jR)
u=p.a
t=p.b
if(v===0){u=new B.bN(u,t)
e.push(u)
t=x.f
if(t!=null)u.bK(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}else{u=new B.aC(u,t)
e.push(u)
t=x.f
if(t!=null)u.bK(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}if(d)o=a0?A.k6o(a1,s,r):A.kyv(w,s,r)
else{n=a5[v]
o=A.dpk(n)==null?A.k6o(A.a_k(n),s,r):A.kyv(n,s,r)}for(u=o.length,m=0;m<o.length;o.length===u||(0,B.J)(o),++m){t=o[m].a
l=t[1]
k=t[2]
j=t[3]
i=q.$1(l)
h=q.$1(k)
g=q.$1(j)
t=new B.qk(i.a,i.b,h.a,h.b,g.a,g.b)
e.push(t)
f=x.f
if(f!=null)t.bK(f)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.T(new B.dU())
return x},
wP(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.ga3M()){x=new B.aq($.I().r,C.T,null,null,B.a([],y.v))
x.T(new B.ff(p.U6(d,e,f)))
return x}x=$.kIq()
B.iN(p)
w=x.a.get(p)
if(w==null){w=B.ap(y.z,y.i)
x.Z(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bs(new B.z(v,t),e,f)
r=w.t(0,s)
if(r==null){if(w.gag(w)>=8)w.bN(0)
q=p.aRV(new B.F(0,0,0+v,0+t),e,f)
r=p.bW5(q.a,q.b,q.c)
w.Z(0,s,r)}return r.ci(new B.r(x,u))},
c5(d,e){return this.wP(d,e,0)},
hi(d){return this.c5(d,null)},
h_(d,e){return this.wP(d,e,this.a.gh0())},
mB(d){return this.h_(d,null)},
gn4(){return!0},
kW(d,e,f,g){if(this.ga3M())d.cJ(this.U6(e,g,0),f)
else d.ai(this.wP(e,g,0),f)},
rt(d,e,f){return this.kW(d,e,f,null)},
eR(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.b0)return
x=t.b
if(x===0){if(u.ga3M())d.cJ(u.U6(e,f,0),t.jJ())
else d.ai(u.wP(e,f,0),t.jJ())
return}if(u.ga3M()){x=u.U6(e,f,-t.grO())
w=u.U6(e,f,t.gh0())
$.I()
v=B.K()
v.r=t.a.gu()
d.uV(x,w,v)
return}d.ai(u.wP(e,f,-(x*t.d)/2),t.jJ())},
U(d,e){return this.eR(d,e,null)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.jV&&e.a.i(0,x.a)&&e.b===x.b&&J.y(e.c,x.c)&&e.d.i(0,x.d)&&e.f.i(0,x.f)&&e.e==x.e&&B.bM(e.r,x.r)&&A.kXZ(e.w,x.w)&&J.y(e.x,x.x)&&e.y===x.y},
ga1(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.cE(v)
x=w.w
if(x==null)x=null
else x=B.cE(new B.nG(x,new A.evA(),B.aI(x).k("nG<1,U?>")))
return B.aD(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
G(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gxn())x="full"
else{w=u.d
x=t.length===0?w.G(0):w.G(0)+", full at "+C.d.aT(t,", ")}t=u.c
v=t==null||t.gaZ(0)?"":" "+t.kx()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.G(0)+")"}}
A.j8.prototype={
hx(d){var x,w=this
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
aYl(d,e){var x,w,v,u=this,t=null,s=d===E.b1
if(s||d===E.aQ)x=C.bo
else{x=u.hx(d)
x=B.eM(new B.ax(x,x))}w=s?D.aLb:D.yy
v=s?u.r:t
return new A.jV(u.a,t,x,v,w,u.w,t,t,0,e)},
Ce(d){return this.aYl(d,C.n)},
apW(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.aQ
x=d.b
if(x==null)x=E.aQ
w=d.c
if(w==null)w=E.aQ
v=d.d
if(v==null)v=E.aQ
if(i===x&&x===w&&w===v)return k.aYl(i,e)
u=new A.evB(k)
t=new A.evC()
s=C.d.m(B.a([i,x,w,v],y.U),E.b1)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.jV(k.a,j,new H.hO(r,q,p,u),l,new B.dy([o,n,m,t]),k.w,j,j,0,e)},
nM(d){return this.apW(d,C.n)},
pj(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.j8(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
Fw(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.j8(v,u,t,s,r,q,x.r,w)},
aZn(d){var x=null
return this.Fw(x,d,x,x,x,x)},
aZy(d){var x=null
return this.Fw(x,x,x,x,d,x)},
aZu(d){var x=null
return this.Fw(x,x,x,d,x,x)},
aZs(d){var x=null
return this.Fw(x,x,d,x,x,x)},
aZm(d){var x=null
return this.Fw(d,x,x,x,x,x)},
aZA(d){var x=null
return this.Fw(x,x,x,x,x,d)},
a7c(d,e,f,g,h){return this.Fw(d,e,f,g,h,null)},
Wh(d,e,f,g){return this.Fw(null,d,e,f,g,null)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.j8&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bM(e.w,w.w)
else x=!0
return x},
ga1(d){var x=this,w=x.w
if(w==null)w=null
else w=B.cE(w)
return B.aD(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.cWB.prototype={}
A.cWC.prototype={}
var z=a.updateTypes(["A(FD?)","ax(jU)","q(jU)"])
A.jeh.prototype={
$1(d){return new B.r(1-Math.sin(d),1-Math.cos(d))},
$S:241}
A.jei.prototype={
$1(d){return new B.r(-Math.cos(d),Math.sin(d))},
$S:241}
A.jej.prototype={
$1(d){return new B.r(Math.cos(d),Math.sin(d))},
$S:241}
A.jek.prototype={
$1(d){return new B.r(-Math.sin(d),Math.cos(d))},
$S:241}
A.jel.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cz(e*d)/e},
$S:10}
A.evD.prototype={
$1(d){return d==null},
$S:z+0}
A.evz.prototype={
$1(d){return d==null||d===D.bB},
$S:z+0}
A.evu.prototype={
$1(d){return A.dpk(d)==null},
$S:1456}
A.evy.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cx(d),w=0,v=0;v<6;++v){u=D.Nx[v]
t=x.t(d,u.a)
if(t!==0)w+=t*A.lbu(u,e,f)}return w},
$S:654}
A.evv.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:654}
A.evx.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eO(this.c.$3(d,x,e)),0))},
$S:1458}
A.evw.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.ax(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.i.K(g,0,1)
if(g===0)return w
x=this.b
x=B.ajX(w,new B.ax(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1459}
A.evt.prototype={
$1(d){var x=this,w=x.b
return x.a[w].aN(0,D.drI[w].ba(0,d.a*x.c)).aN(0,D.dhg[w].ba(0,d.b*x.d))},
$S:257}
A.evA.prototype={
$1(d){return d},
$S:572}
A.evB.prototype={
$1(d){var x
if(d===E.aQ||d===E.b1)x=C.ai
else{x=this.a.hx(d)
x=new B.ax(x,x)}return x},
$S:z+1}
A.evC.prototype={
$1(d){return d===E.b1?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.FD,B.f0)
v(B.cO,[A.jeh,A.jei,A.jej,A.jek,A.evD,A.evz,A.evu,A.evy,A.evv,A.evw,A.evt,A.evA,A.evB,A.evC])
v(B.dq,[A.jel,A.evx])
v(B.U,[A.cWC,A.cWB])
w(A.cbS,A.cWC)
w(A.jV,B.cw)
w(A.j8,A.cWB)
x(A.cWB,B.bi)
x(A.cWC,B.bi)})()
B.ck(b.typeUniverse,JSON.parse('{"jV":{"cw":[],"dY":[]}}'))
var y=(function rtii(){var x=B.H
return{_:x("np"),b:x("o<T<q>>"),g:x("o<r>"),v:x("o<e7>"),K:x("o<ax>"),U:x("o<jU>"),e:x("o<+(r,r,r,r)>"),s:x("o<n>"),n:x("o<q>"),m:x("o<FD?>"),H:x("T<q>"),i:x("iQ"),z:x("+(z,mk?,q)"),S:x("+(r,r,r,r)")}})();(function constants(){var x=a.makeConstList
D.pN=new A.FD(2,"bevel")
D.bB=new A.FD(0,"round")
D.yy=new B.dy([0,0,0,0])
D.dhg=x([C.jR,C.df,F.Gh,F.nu],y.g)
D.lV=new A.FD(1,"continuous")
D.a3X=new A.FD(3,"notch")
D.a3Y=new A.FD(4,"step")
D.a3Z=new A.FD(5,"concave")
D.Nx=x([D.bB,D.lV,D.pN,D.a3X,D.a3Y,D.a3Z],B.H("o<FD>"))
D.dIc=new B.r(0.72,0)
D.dIB=new B.r(0.44,0)
D.aFE=new B.r(0.22,0.22)
D.dXy=new B.dy([C.jR,D.dIc,D.dIB,D.aFE])
D.dHl=new B.r(0,0.44)
D.dHE=new B.r(0,0.72)
D.dXz=new B.dy([D.aFE,D.dHl,D.dHE,C.df])
D.dm7=x([D.dXy,D.dXz],y.e)
D.drI=x([C.df,F.Gh,F.nu,C.jR],y.g)
D.pM=new A.j8(D.bB,4,8,12,16,28,null,null)
D.aLb=new B.dy([1,1,1,1])
D.dXE=new B.dy([C.N,C.N,C.N,C.N])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"lAK","kIq",()=>B.kH("RawCornerBorder paths",B.H("f2<+(z,mk?,q),iQ>")))})()};
(a=>{a["mfB7lKAiCvO6taAyCEL2fhnudJc="]=a.current})($__dart_deferred_initializers__);