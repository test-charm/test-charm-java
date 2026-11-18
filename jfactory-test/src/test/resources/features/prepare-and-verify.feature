# language: zh-CN
功能: 准备数据

# ============================================================================
# jfactory-test 唯一数据规则（R4 为修订版）
#
# R1 客户一致：同一订单的 order.customer、order.lines[].sku.customer、
#    order.trackingPackages[].packageLines[].sku.customer 必须是同一个 Customer。
# R2 SKU 来源：order.lines[].sku 必须属于该订单的 customer；每个 SKU 的
#    skuMappings 必须包含与 order.orderSource 相同的 orderSource。
# R3 包裹数量：trackingPackage.packageLines[].sku 必须来自 order.lines[].sku；
#    同一 SKU 的包裹数量之和等于对应 orderLine.itemQuantity。
# R4 收货与包裹：receiveInfo 永远存在；trackingPackages 只有在
#    status=SUBMITTED 时才允许有数据，NEW/FAILED 时必须为空。
# R5 渠道结构：orderSource=Amazon 时，order.customer.amazonConfig 存在且 available=true；
#    其他渠道不强制。
# R6 优先级：显式测试输入 > JFactory 默认值；Spec 只定义关联/结构/一致性规则，
#    不定义隐藏的业务默认值。未在用例中显式给出的标量值由 JFactory 默认实现生成，
#    不在场景中断言其具体值；输入覆盖依赖字段后重新计算结构；本文件只写成功场景。
# R7 反向关联：所有 mappedBy 集合/一对一关系与拥有方互指。
#
# 默认图（“默认构建”场景共享）：
# 只给开关标志时，JFactory 按 Spec 的关联/结构规则生成完整数据；已有对象按唯一标识复用，不重复创建。
# 默认图中的标量值不由 Spec 预定义，统一使用 JFactory 默认实现；
# 场景只断言显式给出的值、关联结构以及规则推导出的数量关系，不断言未给出的标量默认值。
# 根对象上显式给出的关联/集合替换默认图中的对应节点；父级反向对象只补齐缺失部分，
# 不对已经存在的根对象再展开默认图。
# 以子实体为根（如 ORDER_LINE、TRACKING_PACKAGE、SKU、WAREHOUSE）时，根对象即父默认图中的
# 对应节点，父对象不再额外生成同类型默认子节点。
# - CUSTOMER: 1 AmazonConfig + 1 Sku + 1 SkuMapping
# - ORDER: 1 Customer（含默认 Sku/Mapping）+ 1 OrderLine（使用该 Sku）+ 1 ReceiveInfo
#          + 1 Warehouse + 1 WarehouseProvider
#          + 1 TrackingPackage + 1 TrackingPackageLine（仅 status=SUBMITTED，使用同一 Sku）
# - ORDER_LINE: 1 Order（含默认图）+ 根 OrderLine 使用该订单 Customer 的默认 Sku
# - TRACKING_PACKAGE: 1 Order（含默认图）+ 1 Warehouse + 1 Provider + 根 PackageLine
# - TRACKING_PACKAGE_LINE: 1 TrackingPackage（含默认图）+ 根 PackageLine 使用同一 Sku
# - SKU: 1 Customer + 根 Sku（使用 Customer 默认 Sku）+ 1 SkuMapping
# - SKU_MAPPING: 1 Sku + 1 Customer
# - WAREHOUSE: 1 WarehouseProvider
# - WAREHOUSE_PROVIDER: 1 Warehouse
# - RECEIVE_INFO: 1 Order（含默认图）
# - AMAZON_CONFIG: 1 Customer（含默认图）
#
# 每个基础模式都分两类场景：
# 1. 默认构建：只给必要的开关/标志值，JFactory 生成完整一致数据。
# 2. 覆盖构建：同一个 Spec，用例指定任意字段，覆盖原值并让结构按新值重算。
#
# 说明：本文件是准备数据能力清单，只描述成功数据，不包含错误/冲突用例。
# 当前 Specs.java 尚未实现全部 consistent/structure 规则，因此允许失败，甚至不运行。
# ============================================================================

  场景: 创建对象
    假如存在:
    """
      CUSTOMER: {...}
      """
    那么数据应为:
    """
      CUSTOMER: {...}
      """

## ============================================================================
## 1. Order 维度
## ============================================================================
#
#  # R1/R2/R3/R4/R5/R7；默认构建：只给 status 和 orderSource 两个开关。
#  场景: Order 维度 - 默认构建
#    假如存在:
#    """
#      ORDER: {
#        status: SUBMITTED
#        orderSource: Amazon
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        ORDER: {
#          id: {...}
#          status: SUBMITTED
#          orderSource: Amazon
#          customer: {
#            amazonConfig: {...}
#          }
#          lines: [{
#            sku: {
#              skuMappings: | orderSource |
#                           | Amazon      |
#            }
#          }]
#          receiveInfo: {...}
#          trackingPackages: [{
#            warehouse: {
#              provider: {...}
#            }
#            packageLines: | sku                       | quantity                           |
#                          | ::root.ORDER.lines[0].sku | ::root.ORDER.lines[0].itemQuantity |
#          }]
#        }
#      }
#      """

#  # R1/R3/R6；覆盖构建：指定订单号、客户、明细数量和包裹号，结构按新值重算。
#  场景: Order 维度 - 覆盖构建
#    假如存在:
#    """
#      ORDER: {
#        customerOrderNo: A001
#        status: SUBMITTED
#        orderSource: Amazon
#        customer: {
#          name: Alice
#        }
#        lines: [{
#          sku: {
#            sku: SKU-1
#          }
#          itemQuantity: 5
#        }]
#        trackingPackages: [{
#          trackingId: T-1
#        }]
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        ORDER: {
#          id: {...}
#          customerOrderNo: A001
#          status: SUBMITTED
#          orderSource: Amazon
#          customer: {
#            name: Alice
#          }
#          lines: [{
#            sku: {
#              sku: SKU-1
#            }
#            itemQuantity: 5
#          }]
#          receiveInfo: {...}
#          trackingPackages: [{
#            trackingId: T-1
#            packageLines: [{
#              sku: {
#                sku: SKU-1
#              }
#              quantity: 5
#            }]
#          }]
#        }
#      }
#      """
#      # 期望：输入的行集合替换默认行，包裹行数量按 itemQuantity=5 重算。
#
## ============================================================================
## 2. OrderLine 维度
## ============================================================================
#
#  # R1/R3/R4/R7；默认构建：只给 order.status 开关。
#  场景: OrderLine 维度 - 默认构建
#    假如存在:
#    """
#      ORDER_LINE: {
#        order: {
#          status: SUBMITTED
#        }
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        ORDER_LINE: {
#          id: {...}
#          order: {
#            status: SUBMITTED
#            customer: {...}
#            lines: [{
#              sku: {...}
#            }]
#            receiveInfo: {...}
#            trackingPackages: [{
#              warehouse: {
#                provider: {...}
#              }
#              packageLines: [{
#                sku: {...}
#              }]
#            }]
#          }
#          sku: {...}
#        }
#      }
#      """
#      # 期望：只创建订单项，也能反向补齐订单、客户、SKU、包裹和收货信息。
#
#  # R1/R3/R6；覆盖构建：指定订单号、客户、SKU 和数量。
#  场景: OrderLine 维度 - 覆盖构建
#    假如存在:
#    """
#      ORDER_LINE: {
#        order: {
#          customerOrderNo: A001
#          status: SUBMITTED
#          customer: {
#            name: Alice
#          }
#        }
#        sku: {
#          sku: SKU-1
#        }
#        price: 19.99
#        itemQuantity: 3
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        ORDER_LINE: {
#          order: {
#            customerOrderNo: A001
#            status: SUBMITTED
#            customer: {
#              name: Alice
#            }
#            lines: [{
#              sku: {
#                sku: SKU-1
#              }
#              itemQuantity: 3
#            }]
#            receiveInfo: {...}
#            trackingPackages: [{
#              packageLines: [{
#                sku: {
#                  sku: SKU-1
#                }
#                quantity: 3
#              }]
#            }]
#          }
#          sku: {
#            sku: SKU-1
#          }
#          price: 19.99
#          itemQuantity: 3
#        }
#      }
#      """
#      # 期望：订单项上指定的 SKU、价格和数量覆盖默认值，包裹行同步为 3。
#
## ============================================================================
## 3. TrackingPackage 维度
## ============================================================================
#
#  # R1/R3/R4/R7；默认构建：只给 order.status 开关。
#  场景: TrackingPackage 维度 - 默认构建
#    假如存在:
#    """
#      TRACKING_PACKAGE: {
#        order: {
#          status: SUBMITTED
#        }
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        TRACKING_PACKAGE: {
#          id: {...}
#          order: {
#            status: SUBMITTED
#            customer: {...}
#            lines: [{
#              sku: {...}
#            }]
#            receiveInfo: {...}
#          }
#          warehouse: {
#            provider: {...}
#          }
#          packageLines: [{
#            sku: {...}
#          }]
#        }
#      }
#      """
#      # 期望：包裹自动补齐订单、客户、订单行、SKU、仓库、供应商和包裹行。
#
#  # R1/R3/R6/R7；覆盖构建：指定包裹号、仓库、供应商、订单和包裹行。
#  场景: TrackingPackage 维度 - 覆盖构建
#    假如存在:
#    """
#      TRACKING_PACKAGE: {
#        trackingId: T-1
#        order: {
#          customerOrderNo: A001
#          status: SUBMITTED
#          lines: [{
#            sku: {
#              sku: SKU-1
#            }
#            itemQuantity: 2
#          }]
#        }
#        warehouse: {
#          name: W1
#          provider: {
#            name: P1
#            code: SPREETAIL
#          }
#        }
#        packageLines: [{
#          sku: {
#            sku: SKU-1
#          }
#          quantity: 2
#        }]
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        TRACKING_PACKAGE: {
#          trackingId: T-1
#          order: {
#            customerOrderNo: A001
#            status: SUBMITTED
#            lines: [{
#              sku: {
#                sku: SKU-1
#              }
#              itemQuantity: 2
#            }]
#            receiveInfo: {...}
#          }
#          warehouse: {
#            name: W1
#            provider: {
#              name: P1
#              code: SPREETAIL
#            }
#          }
#          packageLines: [{
#            sku: {
#              sku: SKU-1
#            }
#            quantity: 2
#          }]
#        }
#      }
#      """
#      # 期望：输入覆盖默认包裹号、仓库和包裹行，数量仍满足 R3。
#
## ============================================================================
## 4. TrackingPackageLine 维度
## ============================================================================
#
#  # R1/R3/R6/R7；默认构建：只给 trackingPackage.order.status 开关。
#  场景: TrackingPackageLine 维度 - 默认构建
#    假如存在:
#    """
#      TRACKING_PACKAGE_LINE: {
#        trackingPackage: {
#          order: {
#            status: SUBMITTED
#          }
#        }
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        TRACKING_PACKAGE_LINE: {
#          id: {...}
#          trackingPackage: {
#            order: {
#              status: SUBMITTED
#              customer: {...}
#              lines: [{
#                sku: {...}
#              }]
#              receiveInfo: {...}
#            }
#            warehouse: {
#              provider: {...}
#            }
#            packageLines: [{
#              sku: {...}
#            }]
#          }
#          sku: {...}
#        }
#      }
#      """
#      # 期望：只给包裹行，自动补齐订单行、SKU、客户、包裹、仓库和收货信息。
#
#  # R3/R6；覆盖构建：指定包裹行 SKU 和数量。
#  场景: TrackingPackageLine 维度 - 覆盖构建
#    假如存在:
#    """
#      TRACKING_PACKAGE_LINE: {
#        trackingPackage: {
#          trackingId: T-1
#          order: {
#            customerOrderNo: A001
#            status: SUBMITTED
#          }
#        }
#        sku: {
#          sku: SKU-1
#        }
#        quantity: 3
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        TRACKING_PACKAGE_LINE: {
#          trackingPackage: {
#            trackingId: T-1
#            order: {
#              customerOrderNo: A001
#              status: SUBMITTED
#              lines: [{
#                sku: {
#                  sku: SKU-1
#                }
#                itemQuantity: 3
#              }]
#              receiveInfo: {...}
#            }
#            packageLines: [{
#              sku: {
#                sku: SKU-1
#              }
#              quantity: 3
#            }]
#          }
#          sku: {
#            sku: SKU-1
#          }
#          quantity: 3
#        }
#      }
#      """
#      # 期望：包裹行的 SKU 和数量覆盖默认值，并反向生成数量相同的订单行。
#
## ============================================================================
## 5. Customer 维度
## ============================================================================
#
#  # R1/R2/R5/R7；默认构建：只给 amazonConfig.available 和 mapping.orderSource 开关。
#  场景: Customer 维度 - 默认构建
#    假如存在:
#    """
#      CUSTOMER: {
#        amazonConfig: {
#          available: true
#        }
#        skus: [{
#          skuMappings: [{
#            orderSource: Amazon
#          }]
#        }]
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        CUSTOMER: {
#          id: {...}
#          amazonConfig: {
#            available: true
#          }
#          skus: [{
#            skuMappings: [{
#              orderSource: Amazon
#            }]
#          }]
#        }
#      }
#      """
#      # 期望：客户默认补齐 AmazonConfig 和 Sku；映射渠道使用输入值 Amazon。
#
#  # R2/R5/R6/R7；覆盖构建：指定客户名、配置、SKU 和渠道映射。
#  场景: Customer 维度 - 覆盖构建
#    假如存在:
#    """
#      CUSTOMER: {
#        name: Alice
#        amazonConfig: {
#          sellerId: SELLER-1
#          available: false
#        }
#        skus: [{
#          sku: SKU-1
#          skuMappings: [{
#            orderSource: Walmart
#            orderSku: WMT-1
#          }]
#        }]
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        CUSTOMER: {
#          name: Alice
#          amazonConfig: {
#            sellerId: SELLER-1
#            available: false
#          }
#          skus: [{
#            sku: SKU-1
#            skuMappings: [{
#              orderSource: Walmart
#              orderSku: WMT-1
#            }]
#          }]
#        }
#      }
#      """
#      # 期望：客户字段、配置字段、SKU 和映射均使用输入值。
#
## ============================================================================
## 6. SKU 维度
## ============================================================================
#
#  # R1/R2/R7；默认构建：只给 skuMappings.orderSource 开关。
#  场景: SKU 维度 - 默认构建
#    假如存在:
#    """
#      SKU: {
#        skuMappings: [{
#          orderSource: Amazon
#        }]
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        SKU: {
#          id: {...}
#          customer: {...}
#          skuMappings: [{
#            orderSource: Amazon
#          }]
#        }
#      }
#      """
#      # 期望：SKU 默认补齐 Customer；映射渠道使用输入值 Amazon。
#
#  # R1/R2/R6/R7；覆盖构建：指定 SKU、客户和渠道映射。
#  场景: SKU 维度 - 覆盖构建
#    假如存在:
#    """
#      SKU: {
#        sku: SKU-1
#        customer: {
#          name: Alice
#        }
#        skuMappings: [{
#          orderSource: Walmart
#          orderSku: WMT-1
#        }]
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        SKU: {
#          sku: SKU-1
#          customer: {
#            name: Alice
#          }
#          skuMappings: [{
#            orderSource: Walmart
#            orderSku: WMT-1
#          }]
#        }
#      }
#      """
#      # 期望：SKU、客户和映射使用输入值。
#
## ============================================================================
## 7. SkuMapping 维度
## ============================================================================
#
#  # R1/R2/R7；默认构建：只给 orderSource 开关。
#  场景: SkuMapping 维度 - 默认构建
#    假如存在:
#    """
#      SKU_MAPPING: {
#        orderSource: Amazon
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        SKU_MAPPING: {
#          id: {...}
#          orderSource: Amazon
#          sku: {
#            customer: {...}
#          }
#        }
#      }
#      """
#      # 期望：映射默认补齐 SKU 和 Customer。
#
#  # R1/R2/R6/R7；覆盖构建：指定渠道、订单 SKU 和内部 SKU。
#  场景: SkuMapping 维度 - 覆盖构建
#    假如存在:
#    """
#      SKU_MAPPING: {
#        orderSource: Walmart
#        orderSku: WMT-1
#        sku: {
#          sku: SKU-1
#          customer: {
#            name: Alice
#          }
#        }
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        SKU_MAPPING: {
#          orderSource: Walmart
#          orderSku: WMT-1
#          sku: {
#            sku: SKU-1
#            customer: {
#              name: Alice
#            }
#          }
#        }
#      }
#      """
#      # 期望：映射字段覆盖默认值，SKU 与 Customer 使用输入值。
#
## ============================================================================
## 8. Warehouse 维度
## ============================================================================
#
#  # R7；默认构建：只给 provider.code 开关。
#  场景: Warehouse 维度 - 默认构建
#    假如存在:
#    """
#      WAREHOUSE: {
#        provider: {
#          code: SPREETAIL
#        }
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        WAREHOUSE: {
#          id: {...}
#          provider: {
#            code: SPREETAIL
#            warehouses::size: 1
#          }
#        }
#      }
#      """
#      # 期望：仓库默认补齐 WarehouseProvider，provider.warehouses 数量为 1。
#
#  # R7/R6；覆盖构建：指定仓库名、编码和供应商。
#  场景: Warehouse 维度 - 覆盖构建
#    假如存在:
#    """
#      WAREHOUSE: {
#        name: W1
#        providerCode: SP-01
#        provider: {
#          name: P1
#          code: RED_STAG
#        }
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        WAREHOUSE: {
#          name: W1
#          providerCode: SP-01
#          provider: {
#            name: P1
#            code: RED_STAG
#            warehouses::size: 1
#          }
#        }
#      }
#      """
#      # 期望：仓库和供应商字段全部使用输入值。
#
## ============================================================================
## 9. WarehouseProvider 维度
## ============================================================================
#
#  # R7；默认构建：只给 code 开关。
#  场景: WarehouseProvider 维度 - 默认构建
#    假如存在:
#    """
#      WAREHOUSE_PROVIDER: {
#        code: SPREETAIL
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        WAREHOUSE_PROVIDER: {
#          id: {...}
#          code: SPREETAIL
#          warehouses::size: 1
#        }
#      }
#      """
#      # 期望：供应商默认补齐一个 Warehouse。
#
#  # R7/R6；覆盖构建：指定供应商和仓库列表。
#  场景: WarehouseProvider 维度 - 覆盖构建
#    假如存在:
#    """
#      WAREHOUSE_PROVIDER: {
#        name: P1
#        code: RED_STAG
#        warehouses: [{
#          name: W1
#          providerCode: SP-01
#        },{
#          name: W2
#          providerCode: SP-02
#        }]
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        WAREHOUSE_PROVIDER: {
#          name: P1
#          code: RED_STAG
#          warehouses: [{
#            name: W1
#            providerCode: SP-01
#          },{
#            name: W2
#            providerCode: SP-02
#          }]
#        }
#      }
#      """
#      # 期望：供应商和多个仓库使用输入值。
#
## ============================================================================
## 10. ReceiveInfo 维度
## ============================================================================
#
#  # R4/R7；默认构建：只给 order.status 开关。
#  场景: ReceiveInfo 维度 - 默认构建
#    假如存在:
#    """
#      RECEIVE_INFO: {
#        order: {
#          status: NEW
#        }
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        RECEIVE_INFO: {
#          id: {...}
#          order: {
#            status: NEW
#            customer: {...}
#            lines: [{
#              sku: {...}
#            }]
#          }
#        }
#      }
#      """
#      # 期望：收货信息默认补齐 Order。
#
#  # R4/R6/R7；覆盖构建：指定地址字段和订单字段。
#  场景: ReceiveInfo 维度 - 覆盖构建
#    假如存在:
#    """
#      RECEIVE_INFO: {
#        state: CA
#        city: LA
#        zipCode: 90001
#        order: {
#          customerOrderNo: A001
#          status: NEW
#          customer: {
#            name: Alice
#          }
#        }
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        RECEIVE_INFO: {
#          state: CA
#          city: LA
#          zipCode: 90001
#          order: {
#            customerOrderNo: A001
#            status: NEW
#            customer: {
#              name: Alice
#            }
#            lines: [{
#              sku: {...}
#            }]
#          }
#        }
#      }
#      """
#      # 期望：地址和订单字段使用输入值。
#
## ============================================================================
## 11. AmazonConfig 维度
## ============================================================================
#
#  # R5/R7；默认构建：只给 available 开关。
#  场景: AmazonConfig 维度 - 默认构建
#    假如存在:
#    """
#      AMAZON_CONFIG: {
#        available: true
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        AMAZON_CONFIG: {
#          id: {...}
#          available: true
#          customer: {...}
#        }
#      }
#      """
#      # 期望：AmazonConfig 默认补齐 Customer。
#
#  # R5/R6/R7；覆盖构建：指定 sellerId、available 和客户。
#  场景: AmazonConfig 维度 - 覆盖构建
#    假如存在:
#    """
#      AMAZON_CONFIG: {
#        sellerId: SELLER-1
#        available: false
#        customer: {
#          name: Alice
#        }
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        AMAZON_CONFIG: {
#          sellerId: SELLER-1
#          available: false
#          customer: {
#            name: Alice
#          }
#        }
#      }
#      """
#      # 期望：配置字段覆盖默认值。
#
## ============================================================================
## 12. 一单多行 ↔ 包裹行
## ============================================================================
#
#  # R1/R3/R4；默认构建：提交订单后默认生成一个包裹，包裹行按订单行生成。
#  场景: 一单多行与包裹行 - 默认构建
#    假如存在:
#    """
#      ORDER: {
#        status: SUBMITTED
#        lines: [{
#          sku: {
#            sku: SKU-1
#          }
#          itemQuantity: 2
#        },{
#          sku: {
#            sku: SKU-2
#          }
#          itemQuantity: 3
#        }]
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        ORDER: {
#          id: {...}
#          lines: [{
#            sku: { sku: SKU-1 }
#            itemQuantity: 2
#          },{
#            sku: { sku: SKU-2 }
#            itemQuantity: 3
#          }]
#          receiveInfo: {...}
#          trackingPackages: [{
#            packageLines: [{
#              sku: { sku: SKU-1 }
#              quantity: 2
#            },{
#              sku: { sku: SKU-2 }
#              quantity: 3
#            }]
#          }]
#        }
#      }
#      """
#      # 期望：默认一个包裹；每个订单行生成一条同 SKU、同数量的包裹行。
#
#  # R1/R3/R6；覆盖构建：输入拆成两个包裹，同一 SKU 数量相加仍等于订单数量。
#  场景: 一单多行与包裹行 - 覆盖构建
#    假如存在:
#    """
#      ORDER: {
#        status: SUBMITTED
#        lines: [{
#          sku: {
#            sku: SKU-1
#          }
#          itemQuantity: 2
#        }]
#        trackingPackages: [{
#          trackingId: T-1
#          packageLines: [{
#            sku: {
#              sku: SKU-1
#            }
#            quantity: 1
#          }]
#        },{
#          trackingId: T-2
#          packageLines: [{
#            sku: {
#              sku: SKU-1
#            }
#            quantity: 1
#          }]
#        }]
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        ORDER: {
#          lines: [{
#            sku: { sku: SKU-1 }
#            itemQuantity: 2
#          }]
#          trackingPackages: [{
#            trackingId: T-1
#            packageLines: [{
#              sku: { sku: SKU-1 }
#              quantity: 1
#            }]
#          },{
#            trackingId: T-2
#            packageLines: [{
#              sku: { sku: SKU-1 }
#              quantity: 1
#            }]
#          }]
#        }
#      }
#      """
#      # 期望：1 + 1 = 2，包裹行数量总和与订单行数量一致。
#
## ============================================================================
## 13. 多订单批量
## ============================================================================
#
#  # R1/R2/R3/R4/R5；默认构建：两个订单只给渠道开关，各自生成完整图。
#  场景: 多订单批量 - 默认构建
#    假如存在:
#    """
#      ORDER: [{
#        status: SUBMITTED
#        orderSource: Amazon
#      }{
#        status: SUBMITTED
#        orderSource: Walmart
#      }]
#      """
#    那么数据应为:
#    """
#      : {
#        ORDER: [{
#          id: {...}
#          orderSource: Amazon
#          customer: {...}
#          lines: [{
#            sku: {
#              skuMappings: [{
#                orderSource: Amazon
#              }]
#            }
#          }]
#          receiveInfo: {...}
#          trackingPackages: [{
#            packageLines: [{
#              sku: {...}
#            }]
#          }]
#        }{
#          id: {...}
#          orderSource: Walmart
#          customer: {...}
#          lines: [{
#            sku: {
#              skuMappings: [{
#                orderSource: Walmart
#              }]
#            }
#          }]
#          receiveInfo: {...}
#          trackingPackages: [{
#            packageLines: [{
#              sku: {...}
#            }]
#          }]
#        }]
#      }
#      """
#      # 期望：两个订单各自拥有客户、明细、包裹和收货信息，互不串单。
#
#  # R1/R2/R3/R6；覆盖构建：显式指定两个订单的客户、订单号、SKU 和两个包裹，
#  # 两个订单的包裹按“订单 → 包裹”坐标对齐，不串单。
#  场景: 多订单批量 - 覆盖构建
#    假如存在:
#    """
#      ORDER: [{
#        customerOrderNo: A001
#        status: SUBMITTED
#        customer: {
#          name: Alice
#        }
#        lines: [{
#          sku: {
#            sku: SKU-A1
#          }
#          itemQuantity: 1
#        },{
#          sku: {
#            sku: SKU-A2
#          }
#          itemQuantity: 2
#        }]
#        trackingPackages: [{
#          trackingId: T-A1
#          packageLines: [{
#            sku: {
#              sku: SKU-A1
#            }
#            quantity: 1
#          }]
#        },{
#          trackingId: T-A2
#          packageLines: [{
#            sku: {
#              sku: SKU-A2
#            }
#            quantity: 2
#          }]
#        }]
#      }{
#        customerOrderNo: B001
#        status: SUBMITTED
#        customer: {
#          name: Bob
#        }
#        lines: [{
#          sku: {
#            sku: SKU-B1
#          }
#          itemQuantity: 1
#        },{
#          sku: {
#            sku: SKU-B2
#          }
#          itemQuantity: 2
#        }]
#        trackingPackages: [{
#          trackingId: T-B1
#          packageLines: [{
#            sku: {
#              sku: SKU-B1
#            }
#            quantity: 1
#          }]
#        },{
#          trackingId: T-B2
#          packageLines: [{
#            sku: {
#              sku: SKU-B2
#            }
#            quantity: 2
#          }]
#        }]
#      }]
#      """
#    那么数据应为:
#    """
#      : {
#        ORDER: [{
#          customerOrderNo: A001
#          customer: {
#            name: Alice
#          }
#          lines: [{
#            sku: { sku: SKU-A1 }
#            itemQuantity: 1
#          },{
#            sku: { sku: SKU-A2 }
#            itemQuantity: 2
#          }]
#          trackingPackages: [{
#            trackingId: T-A1
#            packageLines: [{
#              sku: { sku: SKU-A1 }
#              quantity: 1
#            }]
#          },{
#            trackingId: T-A2
#            packageLines: [{
#              sku: { sku: SKU-A2 }
#              quantity: 2
#            }]
#          }]
#        }{
#          customerOrderNo: B001
#          customer: {
#            name: Bob
#          }
#          lines: [{
#            sku: { sku: SKU-B1 }
#            itemQuantity: 1
#          },{
#            sku: { sku: SKU-B2 }
#            itemQuantity: 2
#          }]
#          trackingPackages: [{
#            trackingId: T-B1
#            packageLines: [{
#              sku: { sku: SKU-B1 }
#              quantity: 1
#            }]
#          },{
#            trackingId: T-B2
#            packageLines: [{
#              sku: { sku: SKU-B2 }
#              quantity: 2
#            }]
#          }]
#        }]
#      }
#      """
#      # 期望：两个订单各自两个包裹；每个包裹行只对应本订单的订单行。
#
## ============================================================================
## 14. 复用 Customer
## ============================================================================
#
#  # R6/R7；默认构建：只给唯一标识 customer.name，多个订单复用已有客户。
#  场景: 复用 Customer - 默认构建
#    假如存在:
#    """
#      CUSTOMER: {
#        name: Alice
#      }
#      ORDER: [{
#        status: SUBMITTED
#        customer: {
#          name: Alice
#        }
#      }{
#        status: SUBMITTED
#        customer: {
#          name: Alice
#        }
#      }]
#      """
#    那么数据应为:
#    """
#      : {
#        ORDER: [{
#          customer: {
#            name: Alice
#          }
#          lines: [{
#            sku: {...}
#          }]
#        }{
#          customer: {
#            name: Alice
#          }
#          lines: [{
#            sku: {...}
#          }]
#        }]
#      }
#      """
#      # 期望：两个订单的 customer 都使用 name=Alice。
#
#  # R6/R7；覆盖构建：复用客户的同时覆盖客户其他字段。
#  场景: 复用 Customer - 覆盖构建
#    假如存在:
#    """
#      CUSTOMER: {
#        name: Alice
#      }
#      ORDER: {
#        customerOrderNo: A001
#        status: SUBMITTED
#        customer: {
#          name: Alice
#          amazonConfig: {
#            sellerId: SELLER-1
#            available: true
#          }
#        }
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        ORDER: {
#          customerOrderNo: A001
#          customer: {
#            name: Alice
#            amazonConfig: {
#              sellerId: SELLER-1
#              available: true
#            }
#          }
#        }
#      }
#      """
#      # 期望：客户按 name 复用；订单上指定的 AmazonConfig 字段覆盖原客户配置。
#
## ============================================================================
## 15. 复用 SKU
## ============================================================================
#
#  # R6/R7；默认构建：只给唯一标识 sku.sku，订单行复用已有 SKU。
#  场景: 复用 SKU - 默认构建
#    假如存在:
#    """
#      SKU: {
#        sku: SKU-1
#      }
#      ORDER: {
#        status: SUBMITTED
#        lines: [{
#          sku: {
#            sku: SKU-1
#          }
#        }]
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        ORDER: {
#          lines: [{
#            sku: {
#              sku: SKU-1
#            }
#          }]
#        }
#      }
#      """
#      # 期望：订单行的 sku=SKU-1。
#
#  # R3/R6/R7；覆盖构建：复用 SKU 的同时覆盖订单行数量。
#  场景: 复用 SKU - 覆盖构建
#    假如存在:
#    """
#      SKU: {
#        sku: SKU-1
#      }
#      ORDER: {
#        status: SUBMITTED
#        lines: [{
#          sku: {
#            sku: SKU-1
#          }
#          itemQuantity: 5
#        }]
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        ORDER: {
#          lines: [{
#            sku: {
#              sku: SKU-1
#            }
#            itemQuantity: 5
#          }]
#          trackingPackages: [{
#            packageLines: [{
#              sku: {
#                sku: SKU-1
#              }
#              quantity: 5
#            }]
#          }]
#        }
#      }
#      """
#      # 期望：SKU 按 sku 复用；订单行的 itemQuantity=5 覆盖默认值，包裹数量同步为 5。
#
## ============================================================================
## 16. 追加 OrderLine
## ============================================================================
#
#  # R3/R6/R7；默认构建：已有订单追加订单项，只给 SKU 唯一标识。
#  场景: 追加 OrderLine - 默认构建
#    假如存在:
#    """
#      ORDER: {
#        customerOrderNo: A001
#        status: SUBMITTED
#        lines: [{
#          sku: {
#            sku: SKU-1
#          }
#          itemQuantity: 1
#        }]
#      }
#      """
#    并且存在如下"ORDER_LINE"，并且其"order"为"ORDER.customerOrderNo[A001]"：
#    """
#      sku: {
#        sku: SKU-2
#      }
#    """
#    那么数据应为:
#    """
#      : {
#        ORDER: {
#          customerOrderNo: A001
#          lines: [{
#            sku: { sku: SKU-1 }
#            itemQuantity: 1
#          },{
#            sku: { sku: SKU-2 }
#          }]
#          trackingPackages: [{
#            packageLines: [{
#              sku: { sku: SKU-1 }
#              quantity: 1
#            },{
#              sku: { sku: SKU-2 }
#            }]
#          }]
#        }
#      }
#      """
#      # 期望：追加的订单项和对应的包裹行均存在。
#
#  # R3/R6/R7；覆盖构建：追加订单项时指定数量。
#  场景: 追加 OrderLine - 覆盖构建
#    假如存在:
#    """
#      ORDER: {
#        customerOrderNo: A001
#        status: SUBMITTED
#        lines: [{
#          sku: {
#            sku: SKU-1
#          }
#          itemQuantity: 1
#        }]
#      }
#      """
#    并且存在如下"ORDER_LINE"，并且其"order"为"ORDER.customerOrderNo[A001]"：
#    """
#      sku: {
#        sku: SKU-2
#      }
#      itemQuantity: 4
#    """
#    那么数据应为:
#    """
#      : {
#        ORDER: {
#          customerOrderNo: A001
#          lines: [{
#            sku: { sku: SKU-1 }
#            itemQuantity: 1
#          },{
#            sku: { sku: SKU-2 }
#            itemQuantity: 4
#          }]
#          trackingPackages: [{
#            packageLines: [{
#              sku: { sku: SKU-1 }
#              quantity: 1
#            },{
#              sku: { sku: SKU-2 }
#              quantity: 4
#            }]
#          }]
#        }
#      }
#      """
#      # 期望：追加的订单项数量为 4，包裹行数量同步为 4。
#
## ============================================================================
## 17. 追加 PackageLine
## ============================================================================
#
#  # R3/R6/R7；默认构建：已有包裹追加包裹行，只给 SKU，数量自动取订单行数量。
#  场景: 追加 PackageLine - 默认构建
#    假如存在:
#    """
#      ORDER: {
#        customerOrderNo: A001
#        status: SUBMITTED
#        lines: [{
#          sku: {
#            sku: SKU-1
#          }
#          itemQuantity: 2
#        }]
#        trackingPackages: [{
#          trackingId: T-1
#          packageLines: []
#        }]
#      }
#      """
#    并且存在如下"TRACKING_PACKAGE_LINE"，并且其"trackingPackage"为"TRACKING_PACKAGE.trackingId[T-1]"：
#    """
#      sku: {
#        sku: SKU-1
#      }
#    """
#    那么数据应为:
#    """
#      : {
#        ORDER: {
#          lines: [{
#            sku: { sku: SKU-1 }
#            itemQuantity: 2
#          }]
#          trackingPackages: [{
#            trackingId: T-1
#            packageLines: [{
#              sku: { sku: SKU-1 }
#              quantity: 2
#            }]
#          }]
#        }
#      }
#      """
#      # 期望：包裹行数量自动取对应订单行的 itemQuantity=2。
#
#  # R3/R6/R7；覆盖构建：已有包裹追加第二条包裹行，显式拆包数量。
#  场景: 追加 PackageLine - 覆盖构建
#    假如存在:
#    """
#      ORDER: {
#        customerOrderNo: A001
#        status: SUBMITTED
#        lines: [{
#          sku: {
#            sku: SKU-1
#          }
#          itemQuantity: 2
#        }]
#        trackingPackages: [{
#          trackingId: T-1
#          packageLines: [{
#            sku: {
#              sku: SKU-1
#            }
#            quantity: 1
#          }]
#        }]
#      }
#      """
#    并且存在如下"TRACKING_PACKAGE_LINE"，并且其"trackingPackage"为"TRACKING_PACKAGE.trackingId[T-1]"：
#    """
#      sku: {
#        sku: SKU-1
#      }
#      quantity: 1
#    """
#    那么数据应为:
#    """
#      : {
#        ORDER: {
#          lines: [{
#            sku: { sku: SKU-1 }
#            itemQuantity: 2
#          }]
#          trackingPackages: [{
#            trackingId: T-1
#            packageLines: [{
#              sku: { sku: SKU-1 }
#              quantity: 1
#            },{
#              sku: { sku: SKU-1 }
#              quantity: 1
#            }]
#          }]
#        }
#      }
#      """
#      # 期望：1 + 1 = 2，显式拆包后包裹数量仍与订单行一致。
#
## ============================================================================
## 18. 多客户多 SKU 交叉
## ============================================================================
#
#  # R1/R2/R6；默认构建：只给客户名开关，两个客户各自生成 SKU 和订单。
#  场景: 多客户多 SKU 交叉 - 默认构建
#    假如存在:
#    """
#      CUSTOMER: [{
#        name: Alice
#      }{
#        name: Bob
#      }]
#      ORDER: [{
#        status: SUBMITTED
#        orderSource: Amazon
#        customer: {
#          name: Alice
#        }
#      }{
#        status: SUBMITTED
#        orderSource: Amazon
#        customer: {
#          name: Bob
#        }
#      }]
#      """
#    那么数据应为:
#    """
#      : {
#        ORDER: [{
#          customer: {
#            name: Alice
#          }
#          lines: [{
#            sku: {
#              skuMappings: [{
#                orderSource: Amazon
#              }]
#            }
#          }]
#        }{
#          customer: {
#            name: Bob
#          }
#          lines: [{
#            sku: {
#              skuMappings: [{
#                orderSource: Amazon
#              }]
#            }
#          }]
#        }]
#      }
#      """
#      # 期望：两个订单分别使用 Alice/Bob，且各自的 SKU 映射渠道为 Amazon。
#
#  # R1/R2/R6；覆盖构建：显式指定两个客户的 SKU、渠道和订单行。
#  场景: 多客户多 SKU 交叉 - 覆盖构建
#    假如存在:
#    """
#      CUSTOMER: [{
#        name: Alice
#        skus: [{
#          sku: SKU-A
#          skuMappings: [{
#            orderSource: Amazon
#            orderSku: AMZ-A
#          }]
#        }]
#      }{
#        name: Bob
#        skus: [{
#          sku: SKU-B
#          skuMappings: [{
#            orderSource: Walmart
#            orderSku: WMT-B
#          }]
#        }]
#      }]
#      ORDER: [{
#        customerOrderNo: A001
#        status: SUBMITTED
#        orderSource: Amazon
#        customer: {
#          name: Alice
#        }
#        lines: [{
#          sku: {
#            sku: SKU-A
#          }
#        }]
#      }{
#        customerOrderNo: B001
#        status: SUBMITTED
#        orderSource: Walmart
#        customer: {
#          name: Bob
#        }
#        lines: [{
#          sku: {
#            sku: SKU-B
#          }
#        }]
#      }]
#      """
#    那么数据应为:
#    """
#      : {
#        ORDER: [{
#          customerOrderNo: A001
#          customer: {
#            name: Alice
#            skus: [{
#              sku: SKU-A
#              skuMappings: [{
#                orderSource: Amazon
#                orderSku: AMZ-A
#              }]
#            }]
#          }
#          lines: [{
#            sku: {
#              sku: SKU-A
#              skuMappings: [{
#                orderSource: Amazon
#                orderSku: AMZ-A
#              }]
#            }
#          }]
#        }{
#          customerOrderNo: B001
#          customer: {
#            name: Bob
#            skus: [{
#              sku: SKU-B
#              skuMappings: [{
#                orderSource: Walmart
#                orderSku: WMT-B
#              }]
#            }]
#          }
#          lines: [{
#            sku: {
#              sku: SKU-B
#              skuMappings: [{
#                orderSource: Walmart
#                orderSku: WMT-B
#              }]
#            }
#          }]
#        }]
#      }
#      """
#      # 期望：两个客户的 SKU、渠道和订单行完全隔离。
#
## ============================================================================
## 19. 状态与收货信息
## ============================================================================
#
#  # R4；默认构建：NEW 订单也有 receiveInfo，但没有包裹。
#  场景: 状态与收货信息 - 默认构建
#    假如存在:
#    """
#      ORDER: {
#        status: NEW
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        ORDER: {
#          id: {...}
#          status: NEW
#          receiveInfo: {...}
#          trackingPackages: []
#        }
#      }
#      """
#      # 期望：receiveInfo 永远存在；NEW 状态不允许有包裹。
#
#  # R4/R6；覆盖构建：输入 FAILED 覆盖 Spec 的 NEW，不允许有包裹。
#  场景: 状态与收货信息 - 覆盖构建
#    假如存在:
#    """
#      ORDER: {
#        status: FAILED
#      }
#      """
#    那么数据应为:
#    """
#      : {
#        ORDER: {
#          id: {...}
#          status: FAILED
#          receiveInfo: {...}
#          trackingPackages: []
#        }
#      }
#      """
#      # 期望：输入覆盖 NEW；FAILED 不允许包裹，receiveInfo 仍存在。
