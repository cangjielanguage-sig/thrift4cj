#!/bin/bash

cd ../../../../../compiler/cpp/cmake-build/bin

./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/ThriftTest.thrift

#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/AnnotationTest.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/BrokenConstantsTest.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/ConstantsDemo.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/DebugProtoTest.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/DoubleConstantsTest.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/OptionalRequiredTest.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/ManyOptionals.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/JavaDeepCopyTest.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/EnumContainersTest.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/JavaBinaryDefault.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/VoidMethExceptionsTest.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/CloneObjectsTest.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/partial/thrift_test_schema.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/JavaOptionTypeJdk8Test.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/JavaBeansTest.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/FullCamelTest.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/ReuseObjects.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/UnsafeTypes.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/JavaAnnotationTest.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/JavaDefinitionOrderA.thrift
#./thrift --gen cangjie -out ../../../../test/cangjie/crossrun/test/cangjie/src/test ../../../../test/cangjie/crossrun/test/JavaDefinitionOrderB.thrift
