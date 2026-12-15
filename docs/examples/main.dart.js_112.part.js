((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
nrx(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.dH([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
ocC(d,e,f){var x
A:{if(D.c5===d||D.ot===d){x=e-f
break A}if(D.tG===d){x=e-0.5857864376269049*f
break A}if(D.acC===d||D.acD===d){x=e
break A}if(D.acE===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
mS0(d,e){var x,w=B.mF(d,e,0.3333333333333333)
w.toString
x=B.mF(d,e,0.6666666666666666)
x.toString
return new B.dH([d,w,x,e])},
not(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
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
l.push(new B.dH([v,new B.q(s+t*m,u+w*m),new B.q(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
mR9(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.not(new A.lGh(),new A.lGi(),2)
case 5:return A.not(new A.lGj(),new A.lGk(),2)
case 1:return D.dMF
case 2:return B.a([A.mS0(C.kl,C.dv)],y.e)
case 3:return B.a([A.mS0(C.kl,G.zI),A.mS0(G.zI,C.dv)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.cI(x)))
v=new A.lGl()
u=B.a([C.kl],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.q(v.$2(1-(t-1)/x,e),r))
u.push(new B.q(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.mF(s,p,0.3333333333333333)
o.toString
n=B.mF(s,p,0.6666666666666666)
n.toString
x.push(new B.dH([s,o,n,p]))}return x}},
ojf(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aL(d,y.S)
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
g=new B.q((i+t)/2,(h+s)/2)
C.d.lH(f,w)
C.d.a0J(f,w,B.a([new B.dH([p,new B.q(r,l),new B.q(i,h),g]),new B.dH([g,new B.q(t,s),new B.q(k,j),m])],x))}return f},
nrU(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.ey(8,D.eyE,!1,y.S)
for(x=y.e,w=J.cH(d),v=0;v<6;++v){u=D.U3[v]
t=w.v(d,u.a)
if(t===0)continue
s=A.ojf(A.mR9(u,e,f))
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
r.push(new B.dH([new B.q(o.a+m.a*t,o.b+m.b*t),new B.q(l.a+k.a*t,l.b+k.b*t),new B.q(j.a+i.a*t,j.b+i.b*t),new B.q(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
lKs(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.U3[x]===d?1:0)
return w},
mS_(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cH(d),w=J.cH(e),v=0;v<x.gag(d);++v)u.push(x.v(d,v)+(w.v(e,v)-x.v(d,v))*f)
return u},
a8m(d){var x,w,v
for(x=J.cH(d),w=0,v=1;v<x.gag(d);++v)if(x.v(d,v)>x.v(d,w))w=v
return D.U3[w]},
ekS(d){var x,w,v,u=A.a8m(d).a
for(x=J.cH(d),w=0;w<x.gag(d);++w){v=x.v(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
rq(d,e,f,g,h){var x=null
return new A.m0(h,x,d,f,e?D.aYm:D.CZ,x,x,x,0,g)},
Sl(d){var x,w,v,u=null
A:{if(d instanceof A.m0){x=d
break A}if(d instanceof B.ch){w=d.a
v=d.b
x=A.rq(v,!1,u,w,D.c5)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.rq(v,!1,u,w,D.ot)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.rq(v,!1,u,w,D.tG)
break A}if(d instanceof B.kQ){w=d.a
x=A.rq(C.bm,!0,u,w,D.c5)
break A}x=u
break A}return x},
ndd(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.mS_(d.gaaU(),e.gaaU(),f)
if(d.gaq4()||e.gaq4()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.mS_(d.awd(v),e.awd(v),f))
u=C.d.cJ(w,new A.fSV())
t=B.ff(d.a,e.a,f)
s=A.a8m(x)
r=A.a8m(w[0])
q=A.a8m(w[1])
p=A.a8m(w[2])
o=A.a8m(w[3])
n=B.pR(d.d,e.d,f)
n.toString
m=A.nrx(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bl(l,e.e,f)
else l=f<0.5?l:e.e
k=A.ekS(x)
if(u)w=null
j=B.ov(d.x,e.x,f)
i=B.bl(d.y,e.y,f)
i.toString
return new A.m0(s,new A.cQl(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.ff(d.a,e.a,f)
t=A.a8m(x)
s=B.pR(d.d,e.d,f)
s.toString
r=A.nrx(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bl(q,e.e,f)
else q=f<0.5?q:e.e
p=A.ekS(x)
o=B.ov(d.x,e.x,f)
n=B.bl(d.y,e.y,f)
n.toString
return new A.m0(t,null,s,q,r,p,null,o,n,w)},
nVI(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bx(d[x],e[x]))return!1
return!0},
KO:function KO(d,e){this.a=d
this.b=e},
lGh:function lGh(){},
lGi:function lGi(){},
lGj:function lGj(){},
lGk:function lGk(){},
lGl:function lGl(){},
cQl:function cQl(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
fT3:function fT3(){},
m0:function m0(d,e,f,g,h,i,j,k,l,m){var _=this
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
fT_:function fT_(){},
fSV:function fSV(){},
fSZ:function fSZ(){},
fSW:function fSW(d,e){this.a=d
this.b=e},
fSY:function fSY(d,e,f){this.a=d
this.b=e
this.c=f},
fSX:function fSX(d,e){this.a=d
this.b=e},
fSU:function fSU(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
fT0:function fT0(){},
l3:function l3(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
fT1:function fT1(d){this.a=d},
fT2:function fT2(){},
dK0:function dK0(){},
dK1:function dK1(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[294],A)
D=c[862]
E=c[588]
G=c[901]
H=c[336]
F=c[372]
A.KO.prototype={
a9(){return"RawCornerStyle."+this.b}}
A.cQl.prototype={
gasA(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gaP(d){return C.d.cJ(this.gasA(),new A.fT3())},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.cQl&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga8(d){var x=this
return B.aI(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
lI(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.v("topStart",t.a),new B.v("topEnd",t.b),new B.v("bottomStart",t.c),new B.v("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.aE(s,", ")+")"},
N(d){return this.lI()}}
A.m0.prototype={
gzL(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gaaU(){var x=this.r
return x==null?A.lKs(this.b):x},
gaq4(){if(this.w==null){var x=this.c
x=x==null?null:x.gaP(0)
x=x===!1}else x=!0
return x},
awd(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gasA()[d]
if(w!=null)return A.lKs(w)
return this.gaaU()},
ga8B(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.c5){w=x.c
w=w==null?null:C.d.cJ(w.gasA(),new A.fT_())
w=w!==!1}return w},
aBb(d,e){var x=this,w=x.x
return new A.m0(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.G:w).E(0,d),Math.max(x.y,e),x.a)},
pG(d){return this.aBb(d,0)},
geM(){var x=this.a.ghu()
return new B.K(x,x,x,x)},
a1(d){var x,w=this,v=w.a.a1(d),u=w.d.bp(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bp(0,d)
return new A.m0(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
acj(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.CZ
return new A.m0(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
b3(d){var x=null
return this.acj(x,x,x,d,x)},
jc(d){var x=null
return this.acj(d,x,x,x,x)},
ayi(d,e){return this.acj(d,e,null,null,null)},
jv(d,e){var x=A.Sl(d)
if(x!=null)return A.ndd(x,this,e)
return this.rE(d,e)},
jE(d,e){var x=A.Sl(d)
if(x!=null)return A.ndd(this,x,e)
return this.rF(d,e)},
b1L(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.Y(a4),a1=d.x,a2=a1==null?null:a1.Y(a4)
if(a2==null)a2=C.G
x=a3.aH(-a5)
w=new A.fSZ()
v=new A.fSX(new A.fSW(d,w),new A.fSY(d,Math.max(x.gb6()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.D
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gaq4()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.awd(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.ey(4,d.gaaU(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].r6(0,C.as)
o=g[1].r6(0,C.as)
f=g[2].r6(0,C.as)
e=B.u3(x,g[3].r6(0,C.as),f,a1,o).Gh()
return new B.bC(x,B.a([new B.aA(e.e,e.f),new B.aA(e.r,e.w),new B.aA(e.x,e.y),new B.aA(e.z,e.Q)],y.K),m)},
XV(d,e,f){var x=this.b1L(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.u3(x.a,w[3],t,v,u)},
cbX(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a3.a,d=a3.b,a0=a3.c,a1=a3.d,a2=B.a([new B.q(e,d),new B.q(a0,d),new B.q(a0,a1),new B.q(e,a1)],y.g)
a1=$.A()
e=B.a([],y.v)
x=new B.ab(a1.r,C.O,null,null,e)
for(d=a5==null,w=this.r,a0=w==null,a1=this.b,v=0;v<4;++v){u=(v&1)===1
if(u){t=a4[v]
s=t.a}else{t=a4[v]
s=t.b}r=u?t.b:t.a
q=new A.fSU(a2,v,s,r)
p=q.$1(C.kl)
u=p.a
t=p.b
if(v===0){u=new B.bm(u,t)
e.push(u)
t=x.f
if(t!=null)u.bI(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}else{u=new B.al(u,t)
e.push(u)
t=x.f
if(t!=null)u.bI(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}if(d)o=a0?A.mR9(a1,s,r):A.nrU(w,s,r)
else{n=a5[v]
o=A.ekS(n)==null?A.mR9(A.a8m(n),s,r):A.nrU(n,s,r)}for(u=o.length,m=0;m<o.length;o.length===u||(0,B.H)(o),++m){t=o[m].a
l=t[1]
k=t[2]
j=t[3]
i=q.$1(l)
h=q.$1(k)
g=q.$1(j)
t=new B.oM(i.a,i.b,h.a,h.b,g.a,g.b)
e.push(t)
f=x.f
if(f!=null)t.bI(f)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.J(new B.dc())
return x},
As(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.ga8B()){x=new B.ab($.A().r,C.O,null,null,B.a([],y.v))
x.J(new B.eM(p.XV(d,e,f)))
return x}x=$.nEc()
B.nZ(p)
w=x.a.get(p)
if(w==null){w=B.ay(y.z,y.i)
x.a2(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bC(new B.D(v,t),e,f)
r=w.v(0,s)
if(r==null){if(w.gag(w)>=8)w.c3(0)
q=p.b1L(new B.C(0,0,0+v,0+t),e,f)
r=p.cbX(q.a,q.b,q.c)
w.a2(0,s,r)}return r.c5(new B.q(x,u))},
cr(d,e){return this.As(d,e,0)},
hH(d){return this.cr(d,null)},
fT(d,e){return this.As(d,e,this.a.ghu())},
lT(d){return this.fT(d,null)},
gox(){return!0},
lY(d,e,f,g){if(this.ga8B())d.c4(this.XV(e,g,0),f)
else d.ac(this.As(e,g,0),f)},
un(d,e,f){return this.lY(d,e,f,null)},
fo(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.aY)return
x=t.b
if(x===0){if(u.ga8B())d.c4(u.XV(e,f,0),t.kO())
else d.ac(u.As(e,f,0),t.kO())
return}if(u.ga8B()){x=u.XV(e,f,-t.guD())
w=u.XV(e,f,t.ghu())
$.A()
v=B.G()
v.r=t.a.gt()
d.w5(x,w,v)
return}d.ac(u.As(e,f,-(x*t.d)/2),t.kO())},
M(d,e){return this.fo(d,e,null)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.m0&&e.a.i(0,x.a)&&e.b===x.b&&J.F(e.c,x.c)&&e.d.i(0,x.d)&&e.f.i(0,x.f)&&e.e==x.e&&B.bx(e.r,x.r)&&A.nVI(e.w,x.w)&&J.F(e.x,x.x)&&e.y===x.y},
ga8(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.d0(v)
x=w.w
if(x==null)x=null
else x=B.d0(new B.pU(x,new A.fT0(),B.aM(x).l("pU<1,a8?>")))
return B.aI(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gzL())x="full"
else{w=u.d
x=t.length===0?w.N(0):w.N(0)+", full at "+C.d.aE(t,", ")}t=u.c
v=t==null||t.gaP(0)?"":" "+t.lI()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.N(0)+")"}}
A.l3.prototype={
hE(d){var x,w=this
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
b9i(d,e){var x,w,v,u=this,t=null,s=d===E.bb
if(s||d===E.b2)x=C.bm
else{x=u.hE(d)
x=B.fe(new B.aA(x,x))}w=s?D.aYm:D.CZ
v=s?u.r:t
return new A.m0(u.a,t,x,v,w,u.w,t,t,0,e)},
CG(d){return this.b9i(d,C.p)},
ax7(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.b2
x=d.b
if(x==null)x=E.b2
w=d.c
if(w==null)w=E.b2
v=d.d
if(v==null)v=E.b2
if(i===x&&x===w&&w===v)return k.b9i(i,e)
u=new A.fT1(k)
t=new A.fT2()
s=C.d.k(B.a([i,x,w,v],y.U),E.bb)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.m0(k.a,j,new H.ia(r,q,p,u),l,new B.dH([o,n,m,t]),k.w,j,j,0,e)},
ol(d){return this.ax7(d,C.p)},
qT(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.l3(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
I6(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.l3(v,u,t,s,r,q,x.r,w)},
bah(d){var x=null
return this.I6(x,d,x,x,x,x)},
bas(d){var x=null
return this.I6(x,x,x,x,d,x)},
ban(d){var x=null
return this.I6(x,x,x,d,x,x)},
bal(d){var x=null
return this.I6(x,x,d,x,x,x)},
bag(d){var x=null
return this.I6(d,x,x,x,x,x)},
bau(d){var x=null
return this.I6(x,x,x,x,x,d)},
acl(d,e,f,g,h){return this.I6(d,e,f,g,h,null)},
a_q(d,e,f,g){return this.I6(null,d,e,f,g,null)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.l3&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bx(e.w,w.w)
else x=!0
return x},
ga8(d){var x=this,w=x.w
if(w==null)w=null
else w=B.d0(w)
return B.aI(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.dK0.prototype={}
A.dK1.prototype={}
var z=a.updateTypes(["y(KO?)","aA(lJ)","r(lJ)"])
A.lGh.prototype={
$1(d){return new B.q(1-Math.sin(d),1-Math.cos(d))},
$S:254}
A.lGi.prototype={
$1(d){return new B.q(-Math.cos(d),Math.sin(d))},
$S:254}
A.lGj.prototype={
$1(d){return new B.q(Math.cos(d),Math.sin(d))},
$S:254}
A.lGk.prototype={
$1(d){return new B.q(-Math.sin(d),Math.cos(d))},
$S:254}
A.lGl.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cg(e*d)/e},
$S:15}
A.fT3.prototype={
$1(d){return d==null},
$S:z+0}
A.fT_.prototype={
$1(d){return d==null||d===D.c5},
$S:z+0}
A.fSV.prototype={
$1(d){return A.ekS(d)==null},
$S:1604}
A.fSZ.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cH(d),w=0,v=0;v<6;++v){u=D.U3[v]
t=x.v(d,u.a)
if(t!==0)w+=t*A.ocC(u,e,f)}return w},
$S:718}
A.fSW.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:718}
A.fSY.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.f9(this.c.$3(d,x,e)),0))},
$S:1606}
A.fSX.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.aA(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.i.H(g,0,1)
if(g===0)return w
x=this.b
x=B.YZ(w,new B.aA(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1607}
A.fSU.prototype={
$1(d){var x=this,w=x.b
return x.a[w].av(0,D.dTl[w].bp(0,d.a*x.c)).av(0,D.dGR[w].bp(0,d.b*x.d))},
$S:305}
A.fT0.prototype={
$1(d){return d},
$S:500}
A.fT1.prototype={
$1(d){var x
if(d===E.b2||d===E.bb)x=C.as
else{x=this.a.hE(d)
x=new B.aA(x,x)}return x},
$S:z+1}
A.fT2.prototype={
$1(d){return d===E.bb?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.KO,B.fs)
v(B.da,[A.lGh,A.lGi,A.lGj,A.lGk,A.fT3,A.fT_,A.fSV,A.fSZ,A.fSW,A.fSX,A.fSU,A.fT0,A.fT1,A.fT2])
v(B.dW,[A.lGl,A.fSY])
v(B.a8,[A.dK1,A.dK0])
w(A.cQl,A.dK1)
w(A.m0,B.cX)
w(A.l3,A.dK0)
x(A.dK0,B.bw)
x(A.dK1,B.bw)})()
B.ct(b.typeUniverse,JSON.parse('{"m0":{"cX":[],"eH":[]}}'))
var y=(function rtii(){var x=B.L
return{_:x("pq"),b:x("o<Y<r>>"),g:x("o<q>"),v:x("o<el>"),K:x("o<aA>"),U:x("o<lJ>"),e:x("o<+(q,q,q,q)>"),s:x("o<m>"),n:x("o<r>"),m:x("o<KO?>"),H:x("Y<r>"),i:x("jr"),z:x("+(D,mI?,r)"),S:x("+(q,q,q,q)"),Q:x("ru")}})();(function constants(){var x=a.makeConstList
D.tG=new A.KO(2,"bevel")
D.c5=new A.KO(0,"round")
D.CZ=new B.dH([0,0,0,0])
D.dGR=x([C.kl,C.dv,F.LD,F.nT],y.g)
D.ot=new A.KO(1,"continuous")
D.acC=new A.KO(3,"notch")
D.acD=new A.KO(4,"step")
D.acE=new A.KO(5,"concave")
D.U3=x([D.c5,D.ot,D.tG,D.acC,D.acD,D.acE],B.L("o<KO>"))
D.ebJ=new B.q(0.72,0)
D.ec8=new B.q(0.44,0)
D.aRh=new B.q(0.22,0.22)
D.eyv=new B.dH([C.kl,D.ebJ,D.ec8,D.aRh])
D.eaN=new B.q(0,0.44)
D.eb8=new B.q(0,0.72)
D.eyx=new B.dH([D.aRh,D.eaN,D.eb8,C.dv])
D.dMF=x([D.eyv,D.eyx],y.e)
D.dTl=x([C.dv,F.LD,F.nT,C.kl],y.g)
D.tF=new A.l3(D.c5,4,8,12,16,28,null,null)
D.aYm=new B.dH([1,1,1,1])
D.eyE=new B.dH([C.M,C.M,C.M,C.M])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"oGb","nEc",()=>B.rg("RawCornerBorder paths"))})()};
(a=>{a["iospvqUWF4rNe50fQl8OUeAjPNA="]=a.current})($__dart_deferred_initializers__);