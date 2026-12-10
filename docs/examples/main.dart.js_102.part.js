((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,H,F,A={
l4x(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.dG([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
lKl(d,e,f){var x
A:{if(D.bG===d||D.mI===d){x=e-f
break A}if(D.qh===d){x=e-0.5857864376269049*f
break A}if(D.a60===d||D.a61===d){x=e
break A}if(D.a62===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
kCx(d,e){var x,w=B.lX(d,e,0.3333333333333333)
w.toString
x=B.lX(d,e,0.6666666666666666)
x.toString
return new B.dG([d,w,x,e])},
l2_(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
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
l.push(new B.dG([v,new B.r(s+t*m,u+w*m),new B.r(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
kBV(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.l2_(new A.jGs(),new A.jGt(),2)
case 5:return A.l2_(new A.jGu(),new A.jGv(),2)
case 1:return D.ds8
case 2:return B.a([A.kCx(C.jX,C.dm)],y.e)
case 3:return B.a([A.kCx(C.jX,G.wA),A.kCx(G.wA,C.dm)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.d9(x)))
v=new A.jGw()
u=B.a([C.jX],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.r(v.$2(1-(t-1)/x,e),r))
u.push(new B.r(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.lX(s,p,0.3333333333333333)
o.toString
n=B.lX(s,p,0.6666666666666666)
n.toString
x.push(new B.dG([s,o,n,p]))}return x}},
lQ5(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aQ(d,y.S)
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
C.e.lp(f,w)
C.e.Y0(f,w,B.a([new B.dG([p,new B.r(r,l),new B.r(i,h),g]),new B.dG([g,new B.r(t,s),new B.r(k,j),m])],x))}return f},
l4P(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.em(8,D.e4U,!1,y.S)
for(x=y.e,w=J.cz(d),v=0;v<6;++v){u=D.P6[v]
t=w.u(d,u.a)
if(t===0)continue
s=A.lQ5(A.kBV(u,e,f))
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
r.push(new B.dG([new B.r(o.a+m.a*t,o.b+m.b*t),new B.r(l.a+k.a*t,l.b+k.b*t),new B.r(j.a+i.a*t,j.b+i.b*t),new B.r(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
jJU(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.P6[x]===d?1:0)
return w},
kCw(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cz(d),w=J.cz(e),v=0;v<x.gae(d);++v)u.push(x.u(d,v)+(w.u(e,v)-x.u(d,v))*f)
return u},
a1b(d){var x,w,v
for(x=J.cz(d),w=0,v=1;v<x.gae(d);++v)if(x.u(d,v)>x.u(d,w))w=v
return D.P6[w]},
dzx(d){var x,w,v,u=A.a1b(d).a
for(x=J.cz(d),w=0;w<x.gae(d);++w){v=x.u(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
pl(d,e,f,g,h){var x=null
return new A.ki(h,x,d,f,e?D.aOA:D.zt,x,x,x,0,g)},
Jg(d){var x,w,v,u=null
A:{if(d instanceof A.ki){x=d
break A}if(d instanceof B.c0){w=d.a
v=d.b
x=A.pl(v,!1,u,w,D.bG)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.pl(v,!1,u,w,D.mI)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.pl(v,!1,u,w,D.qh)
break A}if(d instanceof B.jw){w=d.a
x=A.pl(C.bh,!0,u,w,D.bG)
break A}x=u
break A}return x},
kUu(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.kCw(d.ga6o(),e.ga6o(),f)
if(d.gakM()||e.gakM()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.kCw(d.aqc(v),e.aqc(v),f))
u=C.e.cO(w,new A.eKh())
t=B.eA(d.a,e.a,f)
s=A.a1b(x)
r=A.a1b(w[0])
q=A.a1b(w[1])
p=A.a1b(w[2])
o=A.a1b(w[3])
n=B.nS(d.d,e.d,f)
n.toString
m=A.l4x(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.b8(l,e.e,f)
else l=f<0.5?l:e.e
k=A.dzx(x)
if(u)w=null
j=B.mP(d.x,e.x,f)
i=B.b8(d.y,e.y,f)
i.toString
return new A.ki(s,new A.ciU(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.eA(d.a,e.a,f)
t=A.a1b(x)
s=B.nS(d.d,e.d,f)
s.toString
r=A.l4x(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.b8(q,e.e,f)
else q=f<0.5?q:e.e
p=A.dzx(x)
o=B.mP(d.x,e.x,f)
n=B.b8(d.y,e.y,f)
n.toString
return new A.ki(t,null,s,q,r,p,null,o,n,w)},
lve(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bM(d[x],e[x]))return!1
return!0},
Gx:function Gx(d,e){this.a=d
this.b=e},
jGs:function jGs(){},
jGt:function jGt(){},
jGu:function jGu(){},
jGv:function jGv(){},
jGw:function jGw(){},
ciU:function ciU(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
eKq:function eKq(){},
ki:function ki(d,e,f,g,h,i,j,k,l,m){var _=this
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
eKm:function eKm(){},
eKh:function eKh(){},
eKl:function eKl(){},
eKi:function eKi(d,e){this.a=d
this.b=e},
eKk:function eKk(d,e,f){this.a=d
this.b=e
this.c=f},
eKj:function eKj(d,e){this.a=d
this.b=e},
eKg:function eKg(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
eKn:function eKn(){},
jt:function jt(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
eKo:function eKo(d){this.a=d},
eKp:function eKp(){},
d4D:function d4D(){},
d4E:function d4E(){}},D,G,E
J=c[1]
B=c[0]
C=c[2]
H=c[327]
F=c[339]
A=a.updateHolder(c[302],A)
D=c[638]
G=c[815]
E=c[333]
A.Gx.prototype={
a6(){return"RawCornerStyle."+this.b}}
A.ciU.prototype={
gan7(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gaX(d){return C.e.cO(this.gan7(),new A.eKq())},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.ciU&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga3(d){var x=this
return B.aF(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
kJ(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.B("topStart",t.a),new B.B("topEnd",t.b),new B.B("bottomStart",t.c),new B.B("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.e.aU(s,", ")+")"},
I(d){return this.kJ()}}
A.ki.prototype={
gxO(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
ga6o(){var x=this.r
return x==null?A.jJU(this.b):x},
gakM(){if(this.w==null){var x=this.c
x=x==null?null:x.gaX(0)
x=x===!1}else x=!0
return x},
aqc(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.gan7()[d]
if(w!=null)return A.jJU(w)
return this.ga6o()},
ga4m(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.bG){w=x.c
w=w==null?null:C.e.cO(w.gan7(),new A.eKm())
w=w!==!1}return w},
auV(d,e){var x=this,w=x.x
return new A.ki(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.D:w).D(0,d),Math.max(x.y,e),x.a)},
pn(d){return this.auV(d,0)},
geA(){var x=this.a.gh6()
return new B.M(x,x,x,x)},
aa(d){var x,w=this,v=w.a.aa(d),u=w.d.bl(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bl(0,d)
return new A.ki(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
a7K(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.zt
return new A.ki(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
aO(d){var x=null
return this.a7K(x,x,x,d,x)},
im(d){var x=null
return this.a7K(d,x,x,x,x)},
asa(d,e){return this.a7K(d,e,null,null,null)},
iP(d,e){var x=A.Jg(d)
if(x!=null)return A.kUu(x,this,e)
return this.q3(d,e)},
iS(d,e){var x=A.Jg(d)
if(x!=null)return A.kUu(this,x,e)
return this.q4(d,e)},
aTJ(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.V(a4),a1=d.x,a2=a1==null?null:a1.V(a4)
if(a2==null)a2=C.D
x=a3.aP(-a5)
w=new A.eKl()
v=new A.eKj(new A.eKi(d,w),new A.eKk(d,Math.max(x.gbt()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.I
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gakM()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.aqc(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.em(4,d.ga6o(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].pE(0,C.aj)
o=g[1].pE(0,C.aj)
f=g[2].pE(0,C.aj)
e=B.pk(x,g[3].pE(0,C.aj),f,a1,o).E1()
return new B.bz(x,B.a([new B.az(e.e,e.f),new B.az(e.r,e.w),new B.az(e.x,e.y),new B.az(e.z,e.Q)],y.K),m)},
Ui(d,e,f){var x=this.aTJ(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.pk(x.a,w[3],t,v,u)},
bYz(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a3.a,d=a3.b,a0=a3.c,a1=a3.d,a2=B.a([new B.r(e,d),new B.r(a0,d),new B.r(a0,a1),new B.r(e,a1)],y.g)
a1=$.H()
e=B.a([],y.v)
x=new B.am(a1.r,C.S,null,null,e)
for(d=a5==null,w=this.r,a0=w==null,a1=this.b,v=0;v<4;++v){u=(v&1)===1
if(u){t=a4[v]
s=t.a}else{t=a4[v]
s=t.b}r=u?t.b:t.a
q=new A.eKg(a2,v,s,r)
p=q.$1(C.jX)
u=p.a
t=p.b
if(v===0){u=new B.bJ(u,t)
e.push(u)
t=x.f
if(t!=null)u.bI(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}else{u=new B.aw(u,t)
e.push(u)
t=x.f
if(t!=null)u.bI(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}if(d)o=a0?A.kBV(a1,s,r):A.l4P(w,s,r)
else{n=a5[v]
o=A.dzx(n)==null?A.kBV(A.a1b(n),s,r):A.l4P(n,s,r)}for(u=o.length,m=0;m<o.length;o.length===u||(0,B.J)(o),++m){t=o[m].a
l=t[1]
k=t[2]
j=t[3]
i=q.$1(l)
h=q.$1(k)
g=q.$1(j)
t=new B.qP(i.a,i.b,h.a,h.b,g.a,g.b)
e.push(t)
f=x.f
if(f!=null)t.bI(f)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.O(new B.dL())
return x},
xj(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.ga4m()){x=new B.am($.H().r,C.S,null,null,B.a([],y.v))
x.O(new B.f8(p.Ui(d,e,f)))
return x}x=$.leI()
B.mQ(p)
w=x.a.get(p)
if(w==null){w=B.as(y.z,y.i)
x.Y(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bz(new B.y(v,t),e,f)
r=w.u(0,s)
if(r==null){if(w.gae(w)>=8)w.bR(0)
q=p.aTJ(new B.F(0,0,0+v,0+t),e,f)
r=p.bYz(q.a,q.b,q.c)
w.Y(0,s,r)}return r.cl(new B.r(x,u))},
c6(d,e){return this.xj(d,e,0)},
hd(d){return this.c6(d,null)},
fm(d,e){return this.xj(d,e,this.a.gh6())},
l5(d){return this.fm(d,null)},
gne(){return!0},
l2(d,e,f,g){if(this.ga4m())d.cD(this.Ui(e,g,0),f)
else d.af(this.xj(e,g,0),f)},
rV(d,e,f){return this.l2(d,e,f,null)},
f1(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.aM)return
x=t.b
if(x===0){if(u.ga4m())d.cD(u.Ui(e,f,0),t.jS())
else d.af(u.xj(e,f,0),t.jS())
return}if(u.ga4m()){x=u.Ui(e,f,-t.gt7())
w=u.Ui(e,f,t.gh6())
$.H()
v=B.I()
v.r=t.a.gt()
d.vp(x,w,v)
return}d.af(u.xj(e,f,-(x*t.d)/2),t.jS())},
R(d,e){return this.f1(d,e,null)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.ki&&e.a.i(0,x.a)&&e.b===x.b&&J.z(e.c,x.c)&&e.d.i(0,x.d)&&e.f.i(0,x.f)&&e.e==x.e&&B.bM(e.r,x.r)&&A.lve(e.w,x.w)&&J.z(e.x,x.x)&&e.y===x.y},
ga3(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.cD(v)
x=w.w
if(x==null)x=null
else x=B.cD(new B.nW(x,new A.eKn(),B.aI(x).k("nW<1,a0?>")))
return B.aF(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
I(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gxO())x="full"
else{w=u.d
x=t.length===0?w.I(0):w.I(0)+", full at "+C.e.aU(t,", ")}t=u.c
v=t==null||t.gaX(0)?"":" "+t.kJ()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.I(0)+")"}}
A.jt.prototype={
hv(d){var x,w=this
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
b_q(d,e){var x,w,v,u=this,t=null,s=d===E.b2
if(s||d===E.aN)x=C.bh
else{x=u.hv(d)
x=B.eV(new B.az(x,x))}w=s?D.aOA:D.zt
v=s?u.r:t
return new A.ki(u.a,t,x,v,w,u.w,t,t,0,e)},
CF(d){return this.b_q(d,C.p)},
aqZ(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.aN
x=d.b
if(x==null)x=E.aN
w=d.c
if(w==null)w=E.aN
v=d.d
if(v==null)v=E.aN
if(i===x&&x===w&&w===v)return k.b_q(i,e)
u=new A.eKo(k)
t=new A.eKp()
s=C.e.l(B.a([i,x,w,v],y.U),E.b2)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.ki(k.a,j,new H.hU(r,q,p,u),l,new B.dG([o,n,m,t]),k.w,j,j,0,e)},
no(d){return this.aqZ(d,C.p)},
pu(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.jt(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
FQ(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.jt(v,u,t,s,r,q,x.r,w)},
b0r(d){var x=null
return this.FQ(x,d,x,x,x,x)},
b0B(d){var x=null
return this.FQ(x,x,x,x,d,x)},
b0x(d){var x=null
return this.FQ(x,x,x,d,x,x)},
b0v(d){var x=null
return this.FQ(x,x,d,x,x,x)},
b0q(d){var x=null
return this.FQ(d,x,x,x,x,x)},
b0D(d){var x=null
return this.FQ(x,x,x,x,x,d)},
a7N(d,e,f,g,h){return this.FQ(d,e,f,g,h,null)},
WG(d,e,f,g){return this.FQ(null,d,e,f,g,null)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.jt&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bM(e.w,w.w)
else x=!0
return x},
ga3(d){var x=this,w=x.w
if(w==null)w=null
else w=B.cD(w)
return B.aF(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.d4D.prototype={}
A.d4E.prototype={}
var z=a.updateTypes(["A(Gx?)","az(jN)","q(jN)"])
A.jGs.prototype={
$1(d){return new B.r(1-Math.sin(d),1-Math.cos(d))},
$S:227}
A.jGt.prototype={
$1(d){return new B.r(-Math.cos(d),Math.sin(d))},
$S:227}
A.jGu.prototype={
$1(d){return new B.r(Math.cos(d),Math.sin(d))},
$S:227}
A.jGv.prototype={
$1(d){return new B.r(-Math.sin(d),Math.cos(d))},
$S:227}
A.jGw.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cw(e*d)/e},
$S:11}
A.eKq.prototype={
$1(d){return d==null},
$S:z+0}
A.eKm.prototype={
$1(d){return d==null||d===D.bG},
$S:z+0}
A.eKh.prototype={
$1(d){return A.dzx(d)==null},
$S:1460}
A.eKl.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cz(d),w=0,v=0;v<6;++v){u=D.P6[v]
t=x.u(d,u.a)
if(t!==0)w+=t*A.lKl(u,e,f)}return w},
$S:617}
A.eKi.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:617}
A.eKk.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.eO(this.c.$3(d,x,e)),0))},
$S:1462}
A.eKj.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.az(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.i.K(g,0,1)
if(g===0)return w
x=this.b
x=B.an_(w,new B.az(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1463}
A.eKg.prototype={
$1(d){var x=this,w=x.b
return x.a[w].aI(0,D.dxK[w].bl(0,d.a*x.c)).aI(0,D.dne[w].bl(0,d.b*x.d))},
$S:276}
A.eKn.prototype={
$1(d){return d},
$S:561}
A.eKo.prototype={
$1(d){var x
if(d===E.aN||d===E.b2)x=C.aj
else{x=this.a.hv(d)
x=new B.az(x,x)}return x},
$S:z+1}
A.eKp.prototype={
$1(d){return d===E.b2?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.Gx,B.fc)
v(B.cT,[A.jGs,A.jGt,A.jGu,A.jGv,A.eKq,A.eKm,A.eKh,A.eKl,A.eKi,A.eKj,A.eKg,A.eKn,A.eKo,A.eKp])
v(B.dJ,[A.jGw,A.eKk])
v(B.a0,[A.d4E,A.d4D])
w(A.ciU,A.d4E)
w(A.ki,B.cu)
w(A.jt,A.d4D)
x(A.d4D,B.bl)
x(A.d4E,B.bl)})()
B.cl(b.typeUniverse,JSON.parse('{"ki":{"cu":[],"e9":[]}}'))
var y=(function rtii(){var x=B.K
return{_:x("nD"),b:x("p<V<q>>"),g:x("p<r>"),v:x("p<e7>"),K:x("p<az>"),U:x("p<jN>"),e:x("p<+(r,r,r,r)>"),s:x("p<o>"),n:x("p<q>"),m:x("p<Gx?>"),H:x("V<q>"),i:x("jd"),z:x("+(y,la?,q)"),S:x("+(r,r,r,r)"),Q:x("po")}})();(function constants(){var x=a.makeConstList
D.qh=new A.Gx(2,"bevel")
D.bG=new A.Gx(0,"round")
D.zt=new B.dG([0,0,0,0])
D.dne=x([C.jX,C.dm,F.Hv,F.mF],y.g)
D.mI=new A.Gx(1,"continuous")
D.a60=new A.Gx(3,"notch")
D.a61=new A.Gx(4,"step")
D.a62=new A.Gx(5,"concave")
D.P6=x([D.bG,D.mI,D.qh,D.a60,D.a61,D.a62],B.K("p<Gx>"))
D.dQ0=new B.r(0.72,0)
D.dQp=new B.r(0.44,0)
D.aIQ=new B.r(0.22,0.22)
D.e4O=new B.dG([C.jX,D.dQ0,D.dQp,D.aIQ])
D.dPc=new B.r(0,0.44)
D.dPu=new B.r(0,0.72)
D.e4P=new B.dG([D.aIQ,D.dPc,D.dPu,C.dm])
D.ds8=x([D.e4O,D.e4P],y.e)
D.dxK=x([C.dm,F.Hv,F.mF,C.jX],y.g)
D.qg=new A.jt(D.bG,4,8,12,16,28,null,null)
D.aOA=new B.dG([1,1,1,1])
D.e4U=new B.dG([C.M,C.M,C.M,C.M])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"maH","leI",()=>B.qi("RawCornerBorder paths"))})()};
(a=>{a["vI0JOG3jbu6YkiM2W2//5cXdhOA="]=a.current})($__dart_deferred_initializers__);