extension LLVM {

    @frozen public struct Triple: Equatable, Hashable, RawRepresentable {
        public let architecture: Architecture
        public let vendor: Vendor
        public let operatingSystem: OperatingSystem
        public let environment: Environment?

        public init(
            architecture: Architecture,
            vendor: Vendor,
            operatingSystem: OperatingSystem,
            environment: Environment? = nil
        ) {
            self.architecture = architecture
            self.vendor = vendor
            self.operatingSystem = operatingSystem
            self.environment = environment
        }

        public init(_ rawValue: String) throws(Error) {
            let dash = UInt8(ascii: "-")
            var rest = Substring(rawValue).utf8
            guard
                let architecture = Self.component(before: dash, from: &rest),
                let vendor = Self.component(before: dash, from: &rest)
            else {
                throw .components(rawValue)
            }
            let operatingSystem = Self.component(before: dash, from: &rest)
            if operatingSystem != nil, rest.contains(dash) {
                throw .components(rawValue)
            }
            do throws(Architecture.Error) {
                self.architecture = try Architecture(String(architecture))
            } catch {
                throw .architecture(error)
            }
            do throws(Vendor.Error) {
                self.vendor = try Vendor(String(vendor))
            } catch {
                throw .vendor(error)
            }
            do throws(OperatingSystem.Error) {
                self.operatingSystem = try OperatingSystem(String(operatingSystem ?? Substring(rest)))
            } catch {
                throw .operatingSystem(error)
            }
            guard operatingSystem != nil else {
                self.environment = nil
                return
            }
            do throws(Environment.Error) {
                self.environment = try Environment(String(Substring(rest)))
            } catch {
                throw .environment(error)
            }
        }

        public init?(rawValue: String) {
            do throws(Error) {
                try self.init(rawValue)
            } catch {
                return nil
            }
        }
    }
}

extension LLVM.Triple: CustomStringConvertible {
    public var rawValue: String {
        let os = operatingSystem
        var capacity = architecture.description.utf8.count + vendor.description.utf8.count + os.name.utf8.count + 2
        if let version = os.version { capacity += version.description.utf8.count }
        if let environment { capacity &+= environment.description.utf8.count + 1 }
        var result = ""
        result.reserveCapacity(capacity)
        result += architecture.description
        result += "-"
        result += vendor.description
        result += "-"
        result += os.name
        if let version = os.version { result += version.description }
        if let environment {
            result += "-"
            result += environment.description
        }
        return result
    }

    public var description: String { rawValue }
}
