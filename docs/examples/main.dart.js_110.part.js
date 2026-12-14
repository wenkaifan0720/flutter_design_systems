((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
n1E(d,e,f){var x=d.a,w=x[0],v=e.a,u=v[0],t=x[1],s=v[1],r=x[2],q=v[2]
x=x[3]
return new B.dD([w+(u-w)*f,t+(s-t)*f,r+(q-r)*f,x+(v[3]-x)*f])},
nMS(d,e,f){var x
A:{if(D.c_===d||D.oj===d){x=e-f
break A}if(D.to===d){x=e-0.5857864376269049*f
break A}if(D.abi===d||D.abj===d){x=e
break A}if(D.abk===d){x=Math.sqrt(Math.max(e*e+2*e*f,0))-f
break A}x=null}return x},
msY(d,e){var x,w=B.mm(d,e,0.3333333333333333)
w.toString
x=B.mm(d,e,0.6666666666666666)
x.toString
return new B.dD([d,w,x,e])},
mZE(d,e,f){var x,w,v,u,t,s,r,q,p,o,n=1.5707963267948966/f,m=1.3333333333333333*Math.tan(n/4),l=B.a([],y.e)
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
l.push(new B.dD([v,new B.q(s+t*m,u+w*m),new B.q(q.a-o*m,q.b-p*m),d.$1(r)]))}return l},
ms9(d,e,f){var x,w,v,u,t,s,r,q,p,o,n
switch(d.a){case 0:return A.mZE(new A.lkf(),new A.lkg(),2)
case 5:return A.mZE(new A.lkh(),new A.lki(),2)
case 1:return D.dIb
case 2:return B.a([A.msY(C.kx,C.dn)],y.e)
case 3:return B.a([A.msY(C.kx,G.ze),A.msY(G.ze,C.dn)],y.e)
case 4:x=Math.max(e,f)
if(x<8)w=2
else w=x<=16?3:4
x=Math.min(w,Math.max(1,C.i.cE(x)))
v=new A.lkj()
u=B.a([C.kx],y.g)
for(t=1;t<=x;++t){s=t/x
r=v.$2(s,f)
u.push(new B.q(v.$2(1-(t-1)/x,e),r))
u.push(new B.q(v.$2(1-s,e),r))}x=B.a([],y.e)
for(q=0;q<u.length-1;){s=u[q];++q
p=u[q]
o=B.mm(s,p,0.3333333333333333)
o.toString
n=B.mm(s,p,0.6666666666666666)
n.toString
x.push(new B.dD([s,o,n,p]))}return x}},
nTp(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f=B.aM(d,y.S)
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
C.d.lJ(f,w)
C.d.a0a(f,w,B.a([new B.dD([p,new B.q(r,l),new B.q(i,h),g]),new B.dD([g,new B.q(t,s),new B.q(k,j),m])],x))}return f},
n2_(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h=B.er(8,D.esc,!1,y.S)
for(x=y.e,w=J.cM(d),v=0;v<6;++v){u=D.T2[v]
t=w.v(d,u.a)
if(t===0)continue
s=A.nTp(A.ms9(u,e,f))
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
r.push(new B.dD([new B.q(o.a+m.a*t,o.b+m.b*t),new B.q(l.a+k.a*t,l.b+k.b*t),new B.q(j.a+i.a*t,j.b+i.b*t),new B.q(p.a+n.a*t,p.b+n.b*t)]))}h=r}return h},
loh(d){var x,w=B.a([],y.n)
for(x=0;x<6;++x)w.push(D.T2[x]===d?1:0)
return w},
msX(d,e,f){var x,w,v,u=B.a([],y.n)
for(x=J.cM(d),w=J.cM(e),v=0;v<x.gag(d);++v)u.push(x.v(d,v)+(w.v(e,v)-x.v(d,v))*f)
return u},
a77(d){var x,w,v
for(x=J.cM(d),w=0,v=1;v<x.gag(d);++v)if(x.v(d,v)>x.v(d,w))w=v
return D.T2[w]},
ebV(d){var x,w,v,u=A.a77(d).a
for(x=J.cM(d),w=0;w<x.gag(d);++w){v=x.v(d,w)
if(Math.abs(v-(w===u?1:0))>1e-9)return d}return null},
r5(d,e,f,g,h){var x=null
return new A.lL(h,x,d,f,e?D.aWa:D.CA,x,x,x,0,g)},
Rv(d){var x,w,v,u=null
A:{if(d instanceof A.lL){x=d
break A}if(d instanceof B.cf){w=d.a
v=d.b
x=A.r5(v,!1,u,w,D.c_)
break A}if(y.Q.b(d)){w=d.a
v=d.b
x=A.r5(v,!1,u,w,D.oj)
break A}if(y._.b(d)){w=d.a
v=d.b
x=A.r5(v,!1,u,w,D.to)
break A}if(d instanceof B.kA){w=d.a
x=A.r5(C.bh,!0,u,w,D.c_)
break A}x=u
break A}return x},
mOz(d,e,f){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i
if(d===e)return d
x=A.msX(d.gaa_(),e.gaa_(),f)
if(d.gap7()||e.gap7()){if(f===0)return d
if(f===1)return e
w=B.a([],y.b)
for(v=0;v<4;++v)w.push(A.msX(d.ava(v),e.ava(v),f))
u=C.d.cI(w,new A.fGQ())
t=B.f7(d.a,e.a,f)
s=A.a77(x)
r=A.a77(w[0])
q=A.a77(w[1])
p=A.a77(w[2])
o=A.a77(w[3])
n=B.px(d.d,e.d,f)
n.toString
m=A.n1E(d.f,e.f,f)
l=d.e
if(l!=null&&e.e!=null)l=B.bk(l,e.e,f)
else l=f<0.5?l:e.e
k=A.ebV(x)
if(u)w=null
j=B.oh(d.x,e.x,f)
i=B.bk(d.y,e.y,f)
i.toString
return new A.lL(s,new A.cJX(r,q,p,o),n,l,m,k,w,j,i,t)}w=B.f7(d.a,e.a,f)
t=A.a77(x)
s=B.px(d.d,e.d,f)
s.toString
r=A.n1E(d.f,e.f,f)
q=d.e
if(q!=null&&e.e!=null)q=B.bk(q,e.e,f)
else q=f<0.5?q:e.e
p=A.ebV(x)
o=B.oh(d.x,e.x,f)
n=B.bk(d.y,e.y,f)
n.toString
return new A.lL(t,null,s,q,r,p,null,o,n,w)},
nvm(d,e){var x
if(d==null||e==null)return d==null?e==null:d===e
for(x=0;x<4;++x)if(!B.bu(d[x],e[x]))return!1
return!0},
Ka:function Ka(d,e){this.a=d
this.b=e},
lkf:function lkf(){},
lkg:function lkg(){},
lkh:function lkh(){},
lki:function lki(){},
lkj:function lkj(){},
cJX:function cJX(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
fGZ:function fGZ(){},
lL:function lL(d,e,f,g,h,i,j,k,l,m){var _=this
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
fGV:function fGV(){},
fGQ:function fGQ(){},
fGU:function fGU(){},
fGR:function fGR(d,e){this.a=d
this.b=e},
fGT:function fGT(d,e,f){this.a=d
this.b=e
this.c=f},
fGS:function fGS(d,e){this.a=d
this.b=e},
fGP:function fGP(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
fGW:function fGW(){},
kN:function kN(d,e,f,g,h,i,j,k){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k},
fGX:function fGX(d){this.a=d},
fGY:function fGY(){},
dC7:function dC7(){},
dC8:function dC8(){}},D,E,G,H,F
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[292],A)
D=c[846]
E=c[579]
G=c[885]
H=c[334]
F=c[363]
A.Ka.prototype={
a8(){return"RawCornerStyle."+this.b}}
A.cJX.prototype={
garB(){var x=this
return B.a([x.a,x.b,x.c,x.d],y.m)},
gaO(d){return C.d.cI(this.garB(),new A.fGZ())},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.cJX&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d
else x=!0
return x},
ga9(d){var x=this
return B.aI(x.a,x.b,x.c,x.d,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
lz(){var x,w,v,u,t=this,s=B.a([],y.s)
for(x=[new B.w("topStart",t.a),new B.w("topEnd",t.b),new B.w("bottomStart",t.c),new B.w("bottomEnd",t.d)],w=0;w<4;++w){v=x[w]
u=v.b
if(u!=null)s.push(v.a+": "+u.b)}return"RawCornerStyles("+C.d.aF(s,", ")+")"},
N(d){return this.lz()}}
A.lL.prototype={
gzy(){var x=this.f.a
return x[0]>=1&&x[1]>=1&&x[2]>=1&&x[3]>=1},
gaa_(){var x=this.r
return x==null?A.loh(this.b):x},
gap7(){if(this.w==null){var x=this.c
x=x==null?null:x.gaO(0)
x=x===!1}else x=!0
return x},
ava(d){var x,w,v=this.w
if(v!=null)return v[d]
x=this.c
w=x==null?null:x.garB()[d]
if(w!=null)return A.loh(w)
return this.gaa_()},
ga7K(){var x=this,w=!1
if(x.r==null)if(x.w==null)if(x.b===D.c_){w=x.c
w=w==null?null:C.d.cI(w.garB(),new A.fGV())
w=w!==!1}return w},
aA4(d,e){var x=this,w=x.x
return new A.lL(x.b,x.c,x.d,x.e,x.f,x.r,x.w,(w==null?C.G:w).E(0,d),Math.max(x.y,e),x.a)},
pl(d){return this.aA4(d,0)},
geH(){var x=this.a.ghq()
return new B.K(x,x,x,x)},
a7(d){var x,w=this,v=w.a.a7(d),u=w.d.bo(0,d),t=w.e
t=t==null?null:t*d
x=w.x
if(x==null)x=null
else x=x.bo(0,d)
return new A.lL(w.b,w.c,u,t,w.f,w.r,w.w,x,w.y*d,v)},
abn(d,e,f,g,h){var x,w=this,v=g==null?w.a:g,u=d==null?w.d:d
if(e==null)x=w.f
else x=D.CA
return new A.lL(w.b,w.c,u,w.e,x,w.r,w.w,w.x,w.y,v)},
b2(d){var x=null
return this.abn(x,x,x,d,x)},
j5(d){var x=null
return this.abn(d,x,x,x,x)},
axe(d,e){return this.abn(d,e,null,null,null)},
jo(d,e){var x=A.Rv(d)
if(x!=null)return A.mOz(x,this,e)
return this.rt(d,e)},
jv(d,e){var x=A.Rv(d)
if(x!=null)return A.mOz(this,x,e)
return this.ru(d,e)},
b07(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d=this,a0=d.d.Y(a4),a1=d.x,a2=a1==null?null:a1.Y(a4)
if(a2==null)a2=C.G
x=a3.aH(-a5)
w=new A.fGU()
v=new A.fGS(new A.fGR(d,w),new A.fGT(d,Math.max(x.gb6()/2,0),w))
a1=d.f.a
u=a1[0]
t=a1[1]
s=a1[2]
r=a1[3]
q=a4===C.E
a1=y.n
p=q?B.a([t,u,s,r],a1):B.a([u,t,r,s],a1)
if(d.gap7()){a1=y.b
o=B.a([],a1)
for(n=0;n<4;++n)o.push(d.ava(n))
m=q?B.a([o[1],o[0],o[2],o[3]],a1):B.a([o[0],o[1],o[3],o[2]],a1)}else m=null
l=m==null?B.er(4,d.gaa_(),!1,y.H):m
k=a2.a+a5
j=a2.c+a5
i=a2.b+a5
h=a2.d+a5
g=[v.$5(a0.a,k,i,p[0],l[0]),v.$5(a0.b,j,i,p[1],l[1]),v.$5(a0.d,j,h,p[2],l[2]),v.$5(a0.c,k,h,p[3],l[3])]
a1=g[0].qZ(0,C.as)
o=g[1].qZ(0,C.as)
f=g[2].qZ(0,C.as)
e=B.tK(x,g[3].qZ(0,C.as),f,a1,o).G4()
return new B.bz(x,B.a([new B.aB(e.e,e.f),new B.aB(e.r,e.w),new B.aB(e.x,e.y),new B.aB(e.z,e.Q)],y.K),m)},
Xn(d,e,f){var x=this.b07(d,e,f),w=x.b,v=w[0],u=w[1],t=w[2]
return B.tK(x.a,w[3],t,v,u)},
c8Y(a3,a4,a5){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e=a3.a,d=a3.b,a0=a3.c,a1=a3.d,a2=B.a([new B.q(e,d),new B.q(a0,d),new B.q(a0,a1),new B.q(e,a1)],y.g)
a1=$.B()
e=B.a([],y.v)
x=new B.ab(a1.r,C.P,null,null,e)
for(d=a5==null,w=this.r,a0=w==null,a1=this.b,v=0;v<4;++v){u=(v&1)===1
if(u){t=a4[v]
s=t.a}else{t=a4[v]
s=t.b}r=u?t.b:t.a
q=new A.fGP(a2,v,s,r)
p=q.$1(C.kx)
u=p.a
t=p.b
if(v===0){u=new B.by(u,t)
e.push(u)
t=x.f
if(t!=null)u.bL(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}else{u=new B.at(u,t)
e.push(u)
t=x.f
if(t!=null)u.bL(t)
u=x.e
if(u!=null)u.a.delete()
x.e=null}if(d)o=a0?A.ms9(a1,s,r):A.n2_(w,s,r)
else{n=a5[v]
o=A.ebV(n)==null?A.ms9(A.a77(n),s,r):A.n2_(n,s,r)}for(u=o.length,m=0;m<o.length;o.length===u||(0,B.H)(o),++m){t=o[m].a
l=t[1]
k=t[2]
j=t[3]
i=q.$1(l)
h=q.$1(k)
g=q.$1(j)
t=new B.tB(i.a,i.b,h.a,h.b,g.a,g.b)
e.push(t)
f=x.f
if(f!=null)t.bL(f)
t=x.e
if(t!=null)t.a.delete()
x.e=null}}x.M(new B.dj())
return x},
Ae(d,e,f){var x,w,v,u,t,s,r,q,p=this
if(p.ga7K()){x=new B.ab($.B().r,C.P,null,null,B.a([],y.v))
x.M(new B.eH(p.Xn(d,e,f)))
return x}x=$.ndW()
B.nM(p)
w=x.a.get(p)
if(w==null){w=B.ay(y.z,y.i)
x.a1(0,p,w)}x=d.a
v=d.c-x
u=d.b
t=d.d-u
s=new B.bz(new B.A(v,t),e,f)
r=w.v(0,s)
if(r==null){if(w.gag(w)>=8)w.c4(0)
q=p.b07(new B.F(0,0,0+v,0+t),e,f)
r=p.c8Y(q.a,q.b,q.c)
w.a1(0,s,r)}return r.c5(new B.q(x,u))},
cq(d,e){return this.Ae(d,e,0)},
hF(d){return this.cq(d,null)},
fR(d,e){return this.Ae(d,e,this.a.ghq())},
lU(d){return this.fR(d,null)},
gon(){return!0},
lS(d,e,f,g){if(this.ga7K())d.cl(this.Xn(e,g,0),f)
else d.ac(this.Ae(e,g,0),f)},
ug(d,e,f){return this.lS(d,e,f,null)},
fk(d,e,f){var x,w,v,u=this,t=u.a
if(t.c===C.aY)return
x=t.b
if(x===0){if(u.ga7K())d.cl(u.Xn(e,f,0),t.kH())
else d.ac(u.Ae(e,f,0),t.kH())
return}if(u.ga7K()){x=u.Xn(e,f,-t.guw())
w=u.Xn(e,f,t.ghq())
$.B()
v=B.G()
v.r=t.a.gt()
d.vY(x,w,v)
return}d.ac(u.Ae(e,f,-(x*t.d)/2),t.kH())},
L(d,e){return this.fk(d,e,null)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.lL&&e.a.i(0,x.a)&&e.b===x.b&&J.D(e.c,x.c)&&e.d.i(0,x.d)&&e.f.i(0,x.f)&&e.e==x.e&&B.bu(e.r,x.r)&&A.nvm(e.w,x.w)&&J.D(e.x,x.x)&&e.y===x.y},
ga9(d){var x,w=this,v=w.r
if(v==null)v=null
else v=B.cZ(v)
x=w.w
if(x==null)x=null
else x=B.cZ(new B.pA(x,new A.fGW(),B.aO(x).l("pA<1,a8?>")))
return B.aI(w.a,w.b,w.c,w.d,w.f,w.e,v,x,w.x,w.y,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)},
N(d){var x,w,v,u=this,t=u.f.a,s=t[0],r=t[1],q=t[2],p=t[3]
t=B.a([],y.s)
if(s>=1)t.push("topStart")
if(r>=1)t.push("topEnd")
if(q>=1)t.push("bottomStart")
if(p>=1)t.push("bottomEnd")
if(u.gzy())x="full"
else{w=u.d
x=t.length===0?w.N(0):w.N(0)+", full at "+C.d.aF(t,", ")}t=u.c
v=t==null||t.gaO(0)?"":" "+t.lz()+","
return"RawCornerBorder("+u.b.b+","+v+" "+x+", "+u.a.N(0)+")"}}
A.kN.prototype={
hB(d){var x,w=this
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
b7B(d,e){var x,w,v,u=this,t=null,s=d===E.ba
if(s||d===E.b1)x=C.bh
else{x=u.hB(d)
x=B.fa(new B.aB(x,x))}w=s?D.aWa:D.CA
v=s?u.r:t
return new A.lL(u.a,t,x,v,w,u.w,t,t,0,e)},
Cm(d){return this.b7B(d,C.p)},
aw4(d,e){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=this,j=null,i=d.a
if(i==null)i=E.b1
x=d.b
if(x==null)x=E.b1
w=d.c
if(w==null)w=E.b1
v=d.d
if(v==null)v=E.b1
if(i===x&&x===w&&w===v)return k.b7B(i,e)
u=new A.fGX(k)
t=new A.fGY()
s=C.d.k(B.a([i,x,w,v],y.U),E.ba)
r=u.$1(i)
q=u.$1(x)
p=u.$1(w)
u=u.$1(v)
o=t.$1(i)
n=t.$1(x)
m=t.$1(w)
t=t.$1(v)
l=s?k.r:j
return new A.lL(k.a,j,new H.hZ(r,q,p,u),l,new B.dD([o,n,m,t]),k.w,j,j,0,e)},
o7(d){return this.aw4(d,C.p)},
qO(d){var x=this,w=x.r
w=w==null?null:w*d
return new A.kN(x.a,x.b*d,x.c*d,x.d*d,x.e*d,x.f*d,w,x.w)},
HT(d,e,f,g,h,i){var x=this,w=i==null,v=w?x.a:i,u=e==null?x.b:e,t=h==null?x.c:h,s=g==null?x.d:g,r=f==null?x.e:f,q=d==null?x.f:d
w=w?x.w:null
return new A.kN(v,u,t,s,r,q,x.r,w)},
b8A(d){var x=null
return this.HT(x,d,x,x,x,x)},
b8L(d){var x=null
return this.HT(x,x,x,x,d,x)},
b8G(d){var x=null
return this.HT(x,x,x,d,x,x)},
b8E(d){var x=null
return this.HT(x,x,d,x,x,x)},
b8z(d){var x=null
return this.HT(d,x,x,x,x,x)},
b8N(d){var x=null
return this.HT(x,x,x,x,x,d)},
abp(d,e,f,g,h){return this.HT(d,e,f,g,h,null)},
ZT(d,e,f,g){return this.HT(null,d,e,f,g,null)},
i(d,e){var x,w=this
if(e==null)return!1
if(w!==e)x=e instanceof A.kN&&e.a===w.a&&e.b===w.b&&e.c===w.c&&e.d===w.d&&e.e===w.e&&e.f===w.f&&e.r==w.r&&B.bu(e.w,w.w)
else x=!0
return x},
ga9(d){var x=this,w=x.w
if(w==null)w=null
else w=B.cZ(w)
return B.aI(x.a,x.b,x.c,x.d,x.e,x.f,x.r,w,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a,C.a)}}
A.dC7.prototype={}
A.dC8.prototype={}
var z=a.updateTypes(["z(Ka?)","aB(lf)","r(lf)"])
A.lkf.prototype={
$1(d){return new B.q(1-Math.sin(d),1-Math.cos(d))},
$S:254}
A.lkg.prototype={
$1(d){return new B.q(-Math.cos(d),Math.sin(d))},
$S:254}
A.lkh.prototype={
$1(d){return new B.q(Math.cos(d),Math.sin(d))},
$S:254}
A.lki.prototype={
$1(d){return new B.q(-Math.sin(d),Math.cos(d))},
$S:254}
A.lkj.prototype={
$2(d,e){return d<=0||d>=1||e<1?d:C.i.cg(e*d)/e},
$S:15}
A.fGZ.prototype={
$1(d){return d==null},
$S:z+0}
A.fGV.prototype={
$1(d){return d==null||d===D.c_},
$S:z+0}
A.fGQ.prototype={
$1(d){return A.ebV(d)==null},
$S:1581}
A.fGU.prototype={
$3(d,e,f){var x,w,v,u,t
for(x=J.cM(d),w=0,v=0;v<6;++v){u=D.T2[v]
t=x.v(d,u.a)
if(t!==0)w+=t*A.nMS(u,e,f)}return w},
$S:660}
A.fGR.prototype={
$3(d,e,f){if(e<=0)return 0
return Math.max(Math.max(this.b.$3(d,e,f),Math.min(e,this.a.y)),0)},
$S:660}
A.fGT.prototype={
$2(d,e){var x=this.a.e,w=this.b
return x==null?w:Math.min(w,Math.max(B.f6(this.c.$3(d,x,e)),0))},
$S:1583}
A.fGS.prototype={
$5(d,e,f,g,h){var x=this.a,w=new B.aB(x.$3(h,d.a,e),x.$3(h,d.b,f))
g=C.i.H(g,0,1)
if(g===0)return w
x=this.b
x=B.Y2(w,new B.aB(x.$2(h,e),x.$2(h,f)),g)
x.toString
return x},
$S:1584}
A.fGP.prototype={
$1(d){var x=this,w=x.b
return x.a[w].au(0,D.dOO[w].bo(0,d.a*x.c)).au(0,D.dCy[w].bo(0,d.b*x.d))},
$S:311}
A.fGW.prototype={
$1(d){return d},
$S:591}
A.fGX.prototype={
$1(d){var x
if(d===E.b1||d===E.ba)x=C.as
else{x=this.a.hB(d)
x=new B.aB(x,x)}return x},
$S:z+1}
A.fGY.prototype={
$1(d){return d===E.ba?1:0},
$S:z+2};(function inheritance(){var x=a.mixin,w=a.inherit,v=a.inheritMany
w(A.Ka,B.fu)
v(B.db,[A.lkf,A.lkg,A.lkh,A.lki,A.fGZ,A.fGV,A.fGQ,A.fGU,A.fGR,A.fGS,A.fGP,A.fGW,A.fGX,A.fGY])
v(B.dX,[A.lkj,A.fGT])
v(B.a8,[A.dC8,A.dC7])
w(A.cJX,A.dC8)
w(A.lL,B.cV)
w(A.kN,A.dC7)
x(A.dC7,B.bw)
x(A.dC8,B.bw)})()
B.cy(b.typeUniverse,JSON.parse('{"lL":{"cV":[],"eA":[]}}'))
var y=(function rtii(){var x=B.L
return{_:x("pa"),b:x("o<Y<r>>"),g:x("o<q>"),v:x("o<el>"),K:x("o<aB>"),U:x("o<lf>"),e:x("o<+(q,q,q,q)>"),s:x("o<l>"),n:x("o<r>"),m:x("o<Ka?>"),H:x("Y<r>"),i:x("jq"),z:x("+(A,mo?,r)"),S:x("+(q,q,q,q)"),Q:x("ra")}})();(function constants(){var x=a.makeConstList
D.to=new A.Ka(2,"bevel")
D.c_=new A.Ka(0,"round")
D.CA=new B.dD([0,0,0,0])
D.dCy=x([C.kx,C.dn,F.KT,F.nH],y.g)
D.oj=new A.Ka(1,"continuous")
D.abi=new A.Ka(3,"notch")
D.abj=new A.Ka(4,"step")
D.abk=new A.Ka(5,"concave")
D.T2=x([D.c_,D.oj,D.to,D.abi,D.abj,D.abk],B.L("o<Ka>"))
D.e70=new B.q(0.72,0)
D.e7p=new B.q(0.44,0)
D.aPL=new B.q(0.22,0.22)
D.es3=new B.dD([C.kx,D.e70,D.e7p,D.aPL])
D.e65=new B.q(0,0.44)
D.e6r=new B.q(0,0.72)
D.es5=new B.dD([D.aPL,D.e65,D.e6r,C.dn])
D.dIb=x([D.es3,D.es5],y.e)
D.dOO=x([C.dn,F.KT,F.nH,C.kx],y.g)
D.tn=new A.kN(D.c_,4,8,12,16,28,null,null)
D.aWa=new B.dD([1,1,1,1])
D.esc=new B.dD([C.O,C.O,C.O,C.O])})();(function lazyInitializers(){var x=a.lazyFinal
x($,"of6","ndW",()=>B.qT("RawCornerBorder paths"))})()};
(a=>{a["4BKmOflBdl7mh+w/Ad8P6LhuOFQ="]=a.current})($__dart_deferred_initializers__);