((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,H,G,I,F,E,A={
kVB(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.dy([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
lA1(d,e,f){var x
A:{if(D.bF===d||D.mv===d){x=e-f
break A}if(D.qe===d){x=e-0.5857864376269049*f
break A}if(D.a5F===d||D.a5G===d){x=e
break A}if(D.a5H===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
ktx(d,e){var x,w=B.mg(d,e,0.3333333333333333)
w.toString
x=B.mg(d,e,0.6666666666666666)
x.toString
return new B.dy([d,w,x,e])},
kT2(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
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
l.push(new B.dy([v,new B.t(s+t*m,u+w*m),new B.t(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
ksY(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.kT2(new A.jyC(),new A.jyD(),2)
case 5:return A.kT2(new A.jyE(),new A.jyF(),2)
case 1:return D.dt1
case 2:return B.a([A.ktx(C.kq,C.dl)],y.e)
case 3:return B.a([A.ktx(C.kq,G.wv),A.ktx(G.wv,C.dl)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.d4(x)))
v=new A.jyG()
u=B.a([C.kq],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.t(v.$2(1-(t-1)/x,e),r))
u.push(new B.t(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.mg(s,p,0.3333333333333333)
o.toString
n=B.mg(s,p,0.6666666666666666)
n.toString
x.push(new B.dy([s,o,n,p]))}return x}},
lFL(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aM(d,y.S)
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
g=new B.t((i+t)/2,(h+s)/2)
C.e.lf(f,w)
C.e.XP(f,w,B.a([new B.dy([p,new B.t(r,l),new B.t(i,h),g]),new B.dy([g,new B.t(t,s),new B.t(k,j),m])],x))}return f},
kVT(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.ej(8,D.e4s,!1,y.S)
for(x=y.e,w=J.cy(d),v=0;v<6;++v){u=D.OW[v]
t=w.t(d,u.a)
if(t===0)continue
s=A.lFL(A.ksY(u,e,f))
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
r.push(new B.dy([new B.t(o.a+m.a*t,o.b+m.b*t),new B.t(l.a+k.a*t,l.b+k.b*t),new B.t(j.a+i.a*t,j.b+i.b*t),new B.t(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
jBE(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.OW[x]===d?1:0)
return w},
ktw(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cy(d),w=J.cy(e),v=0;v<x.gag(d);++v)u.push(x.t(d,v)+(w.t(e,v)-x.t(d,v))*f)
return u},
a0u(d){var x,w,v
for(x=J.cy(d),w=0,v=1;v<x.gag(d);++v)if(x.t(d,v)>x.t(d,w))w=v
return D.OW[w]},
dxH(d){var x,w,v,u=A.a0u(d).a
for(x=J.cy(d),w=0;w<x.gag(d);++w){v=x.t(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
ph(d,e,f,g,h){var x=null
return new A.k9(h,x,d,f,e?D.aOt:D.zk,x,x,x,0,g)},
Jg(d){var x,w,v,u=null
A:{if(d instanceof A.k9){x=d
break A}if(d instanceof B.cc){w=d.a
v=d.b
x=A.ph(v,!1,u,w,D.bF)
break A}if(d instanceof I.o5){w=d.a
v=d.b
x=A.ph(v,!1,u,w,D.mv)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.ph(v,!1,u,w,D.qe)
break A}if(d instanceof B.jo){w=d.a
x=A.ph(C.bo,!0,u,w,D.bF)
break A}x=u
break A}return x},
kKL(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.ktw(d.ga6d(),e.ga6d(),f)
if(d.gaku()||e.gaku()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.ktw(d.apK(v),e.apK(v),f))
u=C.e.cQ(w,new A.eGv())
t=B.ew(d.a,e.a,f)
s=A.a0u(x)
r=A.a0u(w[0])
q=A.a0u(w[1])
p=A.a0u(w[2])
o=A.a0u(w[3])
n=B.nV(d.d,e.d,f)
n.toString
m=A.kVB(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.b6(l,e.e,f)
else l=f<0.5?l:e.e
k=A.dxH(x)
if(u)w=null
j=B.mM(d.x,e.x,f)
i=B.b6(d.y,e.y,f)
i.toString
return new A.k9(s,new A.chx(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.ew(d.a,e.a,f)
t=A.a0u(x)
s=B.nV(d.d,e.d,f)
s.toString
r=A.kVB(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.b6(q,e.e,f)
else q=f<0.5?q:e.e
p=A.dxH(x)
o=B.mM(d.x,e.x,f)
n=B.b6(d.y,e.y,f)
n.toString
return new A.k9(t,null,s,q,r,p,null,o,n,w)},
lkZ(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bK(d[x],e[x]))return!1
return!0},
Gv:function Gv(d,e){this.a=d
this.b=e},
jyC:function jyC(){},
jyD:function jyD(){},
jyE:function jyE(){},
jyF:function jyF(){},
jyG:function jyG(){},
chx:function chx(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
eGE:function eGE(){},
k9:function k9(d,e,f,g,h,i,j,k,l,m){var _=this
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
eGA:function eGA(){},
eGv:function eGv(){},
eGz:function eGz(){},
eGw:function eGw(d,e){this.a=d
this.b=e},
eGy:function eGy(d,e,f){this.a=d
this.b=e
this.c=f},
eGx:function eGx(d,e){this.a=d
this.b=e},
eGu:function eGu(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
eGB:function eGB(){},
jl:function jl(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
eGC:function eGC(d){this.a=d},
eGD:function eGD(){},
d2Y:function d2Y(){},
d2Z:function d2Z(){}},D
J=c[1]
B=c[0]
C=c[2]
H=c[323]
G=c[792]
I=c[321]
F=c[335]
E=c[330]
A=a.updateHolder(c[298],A)
D=c[626]
A.Gv.prototype={
a7(){return"RawCornerStyle."+this.b}}
A.chx.prototype={
gamK(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gaY(d){return C.e.cQ(this.gamK(),new A.eGE())},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.chx&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga2(d){var x=this
return B.aE(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
kL(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.B("topStart",t.a),new B.B("topEnd",t.b),new B.B("bottomStart",t.c),new B.B("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.e.aT(s,", ")+")"},
H(d){return this.kL()}}
A.k9.prototype={
gxG(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
ga6d(){var x=this.r
return x==null?A.jBE(this.b):x},
gaku(){if(this.w==null){var x=this.c
x=x==null?null:x.gaY(0)
x=x===!1}else x=!0
return x},
apK(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gamK()[d]
if(w!=null)return A.jBE(w)
return this.ga6d()},
ga4c(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.bF){w=x.c
w=w==null?null:C.e.cQ(w.gamK(),new A.eGA())
w=w!==!1}return w},
au8(d,e){var x=this,w=x.x
return new A.k9(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.F:w).D(0,d),Math.max(x.y,e),x.a)},
pj(d){return this.au8(d,0)},
gez(){var x=this.a.ghd()
return new B.L(x,x,x,x)},
a9(d){var x,w=this,v=w.a.a9(d),u=w.d.bc(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bc(0,d)
return new A.k9(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
a7C(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.zk
return new A.k9(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
aS(d){var x=null
return this.a7C(x,x,x,d,x)},
ir(d){var x=null
return this.a7C(d,x,x,x,x)},
arG(d,e){return this.a7C(d,e,null,null,null)},
iT(d,e){var x=A.Jg(d)
if(x!=null)return A.kKL(x,this,e)
return this.pZ(d,e)},
j_(d,e){var x=A.Jg(d)
if(x!=null)return A.kKL(this,x,e)
return this.q_(d,e)},
aT4(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.Y(a4),a1=d.x,a2=a1==null?null:a1.Y(a4)
if(a2==null)a2=C.F
x=a3.aV(-a5)
w=new A.eGz()
v=new A.eGx(new A.eGw(d,w),new A.eGy(d,Math.max(x.gbv()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.I
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gaku()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.apK(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.ej(4,d.ga6d(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].pB(0,C.ai)
o=g[1].pB(0,C.ai)
f=g[2].pB(0,C.ai)
e=B.qj(x,g[3].pB(0,C.ai),f,a1,o).DT()
return new B.by(x,B.a([new B.ay(e.e,e.f),new B.ay(e.r,e.w),new B.ay(e.x,e.y),new B.ay(e.z,e.Q)],y.K),m)},
Up(d,e,f){var x=this.aT4(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.qj(x.a,w[3],t,v,u)},
bY3(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a3.a,d=a3.b,a0=a3.c,a1=a3.d,a2=B.a([new B.t(e,d),new B.t(a0,d),new B.t(a0,a1),new B.t(e,a1)],y.g)
a1=$.H()
e=B.a([],y.v)
x=new B.aq(a1.r,C.T,null,null,e)
for(d=a5==null,w=this.r,a0=w==null,a1=this.b,v=0;v<4;++v){u=(v&1)===1
if(u){t=a4[v]
s=t.a}else{t=a4[v]
s=t.b}r=u?t.b:t.a
q=new A.eGu(a2,v,s,r)
p=q.$1(C.kq)
u=p.a
t=p.b
if(v===0){u=new B.bN(u,t)
e.push(u)
t=x.f
if(t!=null)u.bH(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}else{u=new B.aD(u,t)
e.push(u)
t=x.f
if(t!=null)u.bH(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}if(d)o=a0?A.ksY(a1,s,r):A.kVT(w,s,r)
else{n=a5[v]
o=A.dxH(n)==null?A.ksY(A.a0u(n),s,r):A.kVT(n,s,r)}for(u=o.length,m=0;m<o.length;o.length===u||(0,B.K)(o),++m){t=o[m].a
l=t[1]
k=t[2]
j=t[3]
i=q.$1(l)
h=q.$1(k)
g=q.$1(j)
t=new B.qI(i.a,i.b,h.a,h.b,g.a,g.b)
e.push(t)
f=x.f
if(f!=null)t.bH(f)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.T(new B.dL())
return x},
xa(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.ga4c()){x=new B.aq($.H().r,C.T,null,null,B.a([],y.v))
x.T(new B.fb(p.Up(d,e,f)))
return x}x=$.l53()
B.iO(p)
w=x.a.get(p)
if(w==null){w=B.ap(y.z,y.i)
x.Z(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.by(new B.A(v,t),e,f)
r=w.t(0,s)
if(r==null){if(w.gag(w)>=8)w.bP(0)
q=p.aT4(new B.F(0,0,0+v,0+t),e,f)
r=p.bY3(q.a,q.b,q.c)
w.Z(0,s,r)}return r.cm(new B.t(x,u))},
cb(d,e){return this.xa(d,e,0)},
hs(d){return this.cb(d,null)},
hb(d,e){return this.xa(d,e,this.a.ghd())},
mK(d){return this.hb(d,null)},
gnj(){return!0},
l5(d,e,f,g){if(this.ga4c())d.cO(this.Up(e,g,0),f)
else d.ai(this.xa(e,g,0),f)},
rM(d,e,f){return this.l5(d,e,f,null)},
eY(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.aQ)return
x=t.b
if(x===0){if(u.ga4c())d.cO(u.Up(e,f,0),t.jW())
else d.ai(u.xa(e,f,0),t.jW())
return}if(u.ga4c()){x=u.Up(e,f,-t.gt2())
w=u.Up(e,f,t.ghd())
$.H()
v=B.J()
v.r=t.a.gu()
d.vb(x,w,v)
return}d.ai(u.xa(e,f,-(x*t.d)/2),t.jW())},
U(d,e){return this.eY(d,e,null)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.k9&&e.a.i(0,x.a)&&e.b===x.b&&J.y(e.c,x.c)&&e.d.i(0,x.d)&&e.f.i(0,x.f)&&e.e==x.e&&B.bK(e.r,x.r)&&A.lkZ(e.w,x.w)&&J.y(e.x,x.x)&&e.y===x.y},
ga2(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.cC(v)
x=w.w
if(x==null)x=null
else x=B.cC(new B.o0(x,new A.eGB(),B.aG(x).k("o0<1,X?>")))
return B.aE(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
H(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gxG())x="full"
else{w=u.d
x=t.length===0?w.H(0):w.H(0)+", full at "+C.e.aT(t,", ")}t=u.c
v=t==null||t.gaY(0)?"":" "+t.kL()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.H(0)+")"}}
A.jl.prototype={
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
aZL(d,e){var x,w,v,u=this,t=null,s=d===E.b1
if(s||d===E.aS)x=C.bo
else{x=u.hE(d)
x=B.eU(new B.ay(x,x))}w=s?D.aOt:D.zk
v=s?u.r:t
return new A.k9(u.a,t,x,v,w,u.w,t,t,0,e)},
Cu(d){return this.aZL(d,C.p)},
aqs(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.aS
x=d.b
if(x==null)x=E.aS
w=d.c
if(w==null)w=E.aS
v=d.d
if(v==null)v=E.aS
if(i===x&&x===w&&w===v)return k.aZL(i,e)
u=new A.eGC(k)
t=new A.eGD()
s=C.e.m(B.a([i,x,w,v],y.U),E.b1)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.k9(k.a,j,new H.hS(r,q,p,u),l,new B.dy([o,n,m,t]),k.w,j,j,0,e)},
nA(d){return this.aqs(d,C.p)},
pt(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.jl(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
FM(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.jl(v,u,t,s,r,q,x.r,w)},
b_N(d){var x=null
return this.FM(x,d,x,x,x,x)},
b_Y(d){var x=null
return this.FM(x,x,x,x,d,x)},
b_U(d){var x=null
return this.FM(x,x,x,d,x,x)},
b_S(d){var x=null
return this.FM(x,x,d,x,x,x)},
b_M(d){var x=null
return this.FM(d,x,x,x,x,x)},
b0_(d){var x=null
return this.FM(x,x,x,x,x,d)},
a7F(d,e,f,g,h){return this.FM(d,e,f,g,h,null)},
WA(d,e,f,g){return this.FM(null,d,e,f,g,null)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.jl&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bK(e.w,w.w)
else x=!0
return x},
ga2(d){var x=this,w=x.w
if(w==null)w=null
else w=B.cC(w)
return B.aE(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.d2Y.prototype={}
A.d2Z.prototype={}
var z=a.updateTypes(["z(Gv?)","ay(jF)","q(jF)"])
A.jyC.prototype={
$1(d){return new B.t(1-Math.sin(d),1-Math.cos(d))},
$S:244}
A.jyD.prototype={
$1(d){return new B.t(-Math.cos(d),Math.sin(d))},
$S:244}
A.jyE.prototype={
$1(d){return new B.t(Math.cos(d),Math.sin(d))},
$S:244}
A.jyF.prototype={
$1(d){return new B.t(-Math.sin(d),Math.cos(d))},
$S:244}
A.jyG.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cC(e*d)/e},
$S:11}
A.eGE.prototype={
$1(d){return d==null},
$S:z+0}
A.eGA.prototype={
$1(d){return d==null||d===D.bF},
$S:z+0}
A.eGv.prototype={
$1(d){return A.dxH(d)==null},
$S:1461}
A.eGz.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cy(d),w=0,v=0;v<6;++v){u=D.OW[v]
t=x.t(d,u.a)
if(t!==0)w+=t*A.lA1(u,e,f)}return w},
$S:583}
A.eGw.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:583}
A.eGy.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eM(this.c.$3(d,x,e)),0))},
$S:1463}
A.eGx.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.ay(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.i.K(g,0,1)
if(g===0)return w
x=this.b
x=B.amn(w,new B.ay(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1464}
A.eGu.prototype={
$1(d){var x=this,w=x.b
return x.a[w].aN(0,D.dyJ[w].bc(0,d.a*x.c)).aN(0,D.do5[w].bc(0,d.b*x.d))},
$S:272}
A.eGB.prototype={
$1(d){return d},
$S:548}
A.eGC.prototype={
$1(d){var x
if(d===E.aS||d===E.b1)x=C.ai
else{x=this.a.hE(d)
x=new B.ay(x,x)}return x},
$S:z+1}
A.eGD.prototype={
$1(d){return d===E.b1?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.Gv,B.f4)
v(B.cU,[A.jyC,A.jyD,A.jyE,A.jyF,A.eGE,A.eGA,A.eGv,A.eGz,A.eGw,A.eGx,A.eGu,A.eGB,A.eGC,A.eGD])
v(B.dq,[A.jyG,A.eGy])
v(B.X,[A.d2Z,A.d2Y])
w(A.chx,A.d2Z)
w(A.k9,B.cw)
w(A.jl,A.d2Y)
x(A.d2Y,B.bj)
x(A.d2Z,B.bj)})()
B.cl(b.typeUniverse,JSON.parse('{"k9":{"cw":[],"e3":[]}}'))
var y=(function rtii(){var x=B.I
return{_:x("nF"),b:x("p<U<q>>"),g:x("p<t>"),v:x("p<e6>"),K:x("p<ay>"),U:x("p<jF>"),e:x("p<+(t,t,t,t)>"),s:x("p<n>"),n:x("p<q>"),m:x("p<Gv?>"),H:x("U<q>"),i:x("j_"),z:x("+(A,kS?,q)"),S:x("+(t,t,t,t)")}})();(function constants(){var x=a.makeConstList
D.qe=new A.Gv(2,"bevel")
D.bF=new A.Gv(0,"round")
D.zk=new B.dy([0,0,0,0])
D.do5=x([C.kq,C.dl,F.Hk,F.ms],y.g)
D.mv=new A.Gv(1,"continuous")
D.a5F=new A.Gv(3,"notch")
D.a5G=new A.Gv(4,"step")
D.a5H=new A.Gv(5,"concave")
D.OW=x([D.bF,D.mv,D.qe,D.a5F,D.a5G,D.a5H],B.I("p<Gv>"))
D.dPt=new B.t(0.72,0)
D.dPS=new B.t(0.44,0)
D.aIM=new B.t(0.22,0.22)
D.e4m=new B.dy([C.kq,D.dPt,D.dPS,D.aIM])
D.dOC=new B.t(0,0.44)
D.dOV=new B.t(0,0.72)
D.e4n=new B.dy([D.aIM,D.dOC,D.dOV,C.dl])
D.dt1=x([D.e4m,D.e4n],y.e)
D.dyJ=x([C.dl,F.Hk,F.ms,C.kq],y.g)
D.qd=new A.jl(D.bF,4,8,12,16,28,null,null)
D.aOt=new B.dy([1,1,1,1])
D.e4s=new B.dy([C.N,C.N,C.N,C.N])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"m_N","l53",()=>B.kI("RawCornerBorder paths",B.I("f7<+(A,kS?,q),j_>")))})()};
(a=>{a["+8LXPI8lnejt2+Eccdra4eCFFvk="]=a.current})($__dart_deferred_initializers__);